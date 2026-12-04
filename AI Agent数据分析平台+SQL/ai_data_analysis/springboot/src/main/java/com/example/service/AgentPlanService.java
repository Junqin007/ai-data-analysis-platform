package com.example.service;

import cn.hutool.core.date.DateUtil;
import cn.hutool.core.util.ObjectUtil;
import cn.hutool.core.util.StrUtil;
import cn.hutool.json.JSONArray;
import cn.hutool.json.JSONObject;
import cn.hutool.json.JSONUtil;
import com.example.common.enums.ResultCodeEnum;
import com.example.entity.*;
import com.example.exception.CustomException;
import com.example.mapper.*;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class AgentPlanService {

    @Resource
    private AgentPlanMapper agentPlanMapper;
    @Resource
    private AgentExecutionStepMapper agentExecutionStepMapper;
    @Resource
    private AnalysisQueryMapper analysisQueryMapper;
    @Resource
    private AnalysisReportMapper analysisReportMapper;
    @Resource
    private DatasetMapper datasetMapper;
    @Resource
    private DatasetTableMapper datasetTableMapper;
    @Resource
    private DatasetFieldMapper datasetFieldMapper;
    @Resource
    private MetricDefinitionMapper metricDefinitionMapper;
    @Resource
    private AiChatService aiChatService;
    @Resource
    private AiModelSelectorService aiModelSelectorService;
    @Resource
    private AccessControlService accessControlService;

    public AgentPlan generatePlan(AgentPlanRequest request) {
        if (ObjectUtil.isNull(request.getDatasetId()) || StrUtil.isBlank(request.getGoal())) {
            throw new CustomException(ResultCodeEnum.PARAM_LOST_ERROR);
        }
        Dataset dataset = datasetMapper.selectById(request.getDatasetId());
        if (ObjectUtil.isNull(dataset)) {
            throw new CustomException("5014", "数据集不存在");
        }
        AiModelConfig modelConfig = aiModelSelectorService.selectModel(request.getModelConfigId(), AiModelSelectorService.PURPOSE_TEXT);
        String context = buildDatasetContext(request.getDatasetId());
        String prompt = "你是AI数据分析Agent计划生成器。请根据分析目标、数据集结构和指标口径生成分析计划，只返回JSON，包含title和steps字段。steps是数组，每步包含stepName、analysisQuestion、expectedSqlPurpose、chartSuggestion。分析目标："
                + request.getGoal() + "。数据集上下文：" + context;
        String aiResponse = aiChatService.chat(modelConfig, prompt);
        JSONObject jsonObject = parseJsonObject(aiResponse);

        AgentPlan agentPlan = new AgentPlan();
        agentPlan.setConversationId(request.getConversationId());
        agentPlan.setDatasetId(request.getDatasetId());
        agentPlan.setModelConfigId(modelConfig.getId());
        agentPlan.setGoal(request.getGoal());
        agentPlan.setPlanTitle(jsonObject.getStr("title"));
        agentPlan.setPlanSteps(toJsonText(jsonObject.get("steps")));
        agentPlan.setRawResponse(aiResponse);
        agentPlan.setStatus("已生成");
        String now = DateUtil.now();
        agentPlan.setUpdateTime(now);
        AgentPlan oldPlan = null;
        if (request.getConversationId() != null) {
            AgentPlan query = new AgentPlan();
            query.setConversationId(request.getConversationId());
            List<AgentPlan> oldPlans = agentPlanMapper.selectAll(query);
            if (!oldPlans.isEmpty()) {
                oldPlan = oldPlans.get(0);
                for (int i = 1; i < oldPlans.size(); i++) {
                    clearPlanRuntimeData(oldPlans.get(i).getId());
                    agentPlanMapper.deleteById(oldPlans.get(i).getId());
                }
            }
        }
        if (oldPlan == null) {
            agentPlan.setCreateTime(now);
            agentPlanMapper.insert(agentPlan);
        } else {
            clearPlanRuntimeData(oldPlan.getId());
            agentPlan.setId(oldPlan.getId());
            agentPlan.setCreateTime(oldPlan.getCreateTime());
            agentPlanMapper.updateById(agentPlan);
        }
        return agentPlanMapper.selectById(agentPlan.getId());
    }

    public List<AgentPlan> selectAll(AgentPlan agentPlan) {
        Integer userId = accessControlService.currentUserIdForDataScope();
        if (userId != null) {
            agentPlan.setUserId(userId);
        }
        return agentPlanMapper.selectAll(agentPlan);
    }

    public PageInfo<AgentPlan> selectPage(AgentPlan agentPlan, Integer pageNum, Integer pageSize) {
        Integer userId = accessControlService.currentUserIdForDataScope();
        if (userId != null) {
            agentPlan.setUserId(userId);
        }
        PageHelper.startPage(pageNum, pageSize);
        List<AgentPlan> list = agentPlanMapper.selectAll(agentPlan);
        return PageInfo.of(list);
    }

    public void deleteById(Integer id) {
        clearPlanRuntimeData(id);
        agentPlanMapper.deleteById(id);
    }

    private void clearPlanRuntimeData(Integer planId) {
        AgentExecutionStep query = new AgentExecutionStep();
        query.setPlanId(planId);
        List<AgentExecutionStep> steps = agentExecutionStepMapper.selectAll(query);
        for (AgentExecutionStep step : steps) {
            if (step.getAnalysisQueryId() != null) {
                analysisQueryMapper.deleteById(step.getAnalysisQueryId());
            }
        }
        analysisReportMapper.deleteByPlanId(planId);
        agentExecutionStepMapper.deleteByPlanId(planId);
    }

    private String buildDatasetContext(Integer datasetId) {
        JSONObject context = new JSONObject();
        DatasetTable tableQuery = new DatasetTable();
        tableQuery.setDatasetId(datasetId);
        tableQuery.setStatus("启用");
        JSONArray tables = new JSONArray();
        for (DatasetTable table : datasetTableMapper.selectAll(tableQuery)) {
            JSONObject tableJson = new JSONObject();
            tableJson.set("tableName", table.getTableName());
            tableJson.set("tableComment", table.getTableComment());
            tableJson.set("relationDescription", table.getRelationDescription());
            DatasetField fieldQuery = new DatasetField();
            fieldQuery.setTableId(table.getId());
            JSONArray fields = new JSONArray();
            for (DatasetField field : datasetFieldMapper.selectAll(fieldQuery)) {
                fields.add(new JSONObject().set("fieldName", field.getFieldName()).set("fieldComment", field.getFieldComment()).set("semanticType", field.getSemanticType()));
            }
            tableJson.set("fields", fields);
            tables.add(tableJson);
        }
        MetricDefinition metricQuery = new MetricDefinition();
        metricQuery.setDatasetId(datasetId);
        metricQuery.setStatus("启用");
        JSONArray metrics = new JSONArray();
        for (MetricDefinition metric : metricDefinitionMapper.selectAll(metricQuery)) {
            metrics.add(new JSONObject().set("metricName", metric.getMetricName()).set("formula", metric.getFormula()).set("sqlExpression", metric.getSqlExpression()));
        }
        context.set("tables", tables);
        context.set("metrics", metrics);
        return context.toString();
    }

    private JSONObject parseJsonObject(String aiResponse) {
        String content = StrUtil.trim(aiResponse);
        content = StrUtil.removePrefix(content, "```json");
        content = StrUtil.removePrefix(content, "```");
        content = StrUtil.removeSuffix(content, "```");
        return JSONUtil.parseObj(StrUtil.trim(content));
    }

    private String toJsonText(Object value) {
        return value == null ? "" : value.toString();
    }
}
