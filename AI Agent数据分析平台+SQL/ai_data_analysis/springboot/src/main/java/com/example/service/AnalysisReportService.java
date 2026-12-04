package com.example.service;

import cn.hutool.core.date.DateUtil;
import cn.hutool.core.util.ObjectUtil;
import cn.hutool.core.util.StrUtil;
import cn.hutool.json.JSONArray;
import cn.hutool.json.JSONObject;
import com.example.entity.*;
import com.example.exception.CustomException;
import com.example.mapper.*;
import com.example.utils.TokenUtils;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class AnalysisReportService {

    @Resource
    private AnalysisReportMapper analysisReportMapper;
    @Resource
    private AgentPlanMapper agentPlanMapper;
    @Resource
    private AgentExecutionStepMapper agentExecutionStepMapper;
    @Resource
    private AnalysisQueryMapper analysisQueryMapper;
    @Resource
    private PromptTemplateMapper promptTemplateMapper;
    @Resource
    private AiChatService aiChatService;
    @Resource
    private AiModelSelectorService aiModelSelectorService;
    @Resource
    private AccessControlService accessControlService;

    public AnalysisReport generateReport(AnalysisReportRequest request) {
        if (ObjectUtil.isNull(request.getPlanId())) {
            throw new CustomException("5023", "请选择分析计划");
        }
        AgentPlan plan = agentPlanMapper.selectById(request.getPlanId());
        if (plan == null) {
            throw new CustomException("5022", "分析计划不存在");
        }
        AiModelConfig modelConfig = aiModelSelectorService.selectModel(request.getModelConfigId(), AiModelSelectorService.PURPOSE_REPORT, AiModelSelectorService.PURPOSE_TEXT);
        PromptTemplate template = getPromptTemplate();
        String analysisSteps = buildAnalysisSteps(plan.getId());
        String prompt = template.getContent().replace("{analysisSteps}", analysisSteps);
        String response = aiChatService.chat(modelConfig, prompt);
        AnalysisReport report = new AnalysisReport();
        report.setConversationId(plan.getConversationId());
        report.setPlanId(plan.getId());
        report.setDatasetId(plan.getDatasetId());
        report.setModelConfigId(modelConfig.getId());
        report.setAnalysisGoal(plan.getGoal());
        report.setReportTitle(plan.getPlanTitle());
        report.setReportContent(response);
        report.setRawResponse(response);
        report.setReportStatus("已生成");
        User currentUser = TokenUtils.getCurrentUser();
        if (currentUser != null) {
            report.setUserId(currentUser.getId());
        }
        String now = DateUtil.now();
        report.setUpdateTime(now);
        AnalysisReport oldReport = analysisReportMapper.selectByPlanId(plan.getId());
        if (oldReport == null) {
            report.setCreateTime(now);
            analysisReportMapper.insert(report);
        } else {
            report.setId(oldReport.getId());
            report.setCreateTime(oldReport.getCreateTime());
            analysisReportMapper.updateById(report);
            analysisReportMapper.deleteOtherByPlanId(plan.getId(), oldReport.getId());
        }
        return analysisReportMapper.selectById(report.getId());
    }

    private String buildAnalysisSteps(Integer planId) {
        AgentExecutionStep query = new AgentExecutionStep();
        query.setPlanId(planId);
        List<AgentExecutionStep> steps = agentExecutionStepMapper.selectAll(query);
        JSONArray array = new JSONArray();
        for (AgentExecutionStep step : steps) {
            JSONObject item = new JSONObject();
            item.set("stepName", step.getStepName());
            item.set("analysisQuestion", step.getAnalysisQuestion());
            item.set("executionStatus", step.getExecutionStatus());
            item.set("outputSummary", step.getOutputSummary());
            if (step.getAnalysisQueryId() != null) {
                AnalysisQuery analysisQuery = analysisQueryMapper.selectById(step.getAnalysisQueryId());
                if (analysisQuery != null) {
                    item.set("sql", analysisQuery.getSafeSql());
                    item.set("resultSummary", analysisQuery.getResultSummary());
                    item.set("dataInsight", analysisQuery.getDataInsight());
                }
            }
            array.add(item);
        }
        return array.toString();
    }

    public PageInfo<AnalysisReport> selectPage(AnalysisReport analysisReport, Integer pageNum, Integer pageSize) {
        Integer userId = accessControlService.currentUserIdForDataScope();
        if (userId != null) {
            analysisReport.setUserId(userId);
        }
        PageHelper.startPage(pageNum, pageSize);
        return PageInfo.of(analysisReportMapper.selectAll(analysisReport));
    }

    public JSONObject selectDetail(Integer id) {
        AnalysisReport report = analysisReportMapper.selectById(id);
        if (report == null) {
            throw new CustomException("5024", "分析报告不存在");
        }
        JSONObject detail = new JSONObject();
        detail.set("report", report);
        detail.set("charts", buildReportCharts(report.getPlanId()));
        return detail;
    }

    public void deleteById(Integer id) {
        AnalysisReport report = analysisReportMapper.selectById(id);
        if (report == null) {
            throw new CustomException("5024", "分析报告不存在");
        }
        analysisReportMapper.deleteById(id);
    }

    private JSONArray buildReportCharts(Integer planId) {
        AgentExecutionStep query = new AgentExecutionStep();
        query.setPlanId(planId);
        List<AgentExecutionStep> steps = agentExecutionStepMapper.selectAll(query);
        JSONArray charts = new JSONArray();
        for (AgentExecutionStep step : steps) {
            if (step.getAnalysisQueryId() == null) {
                continue;
            }
            AnalysisQuery analysisQuery = analysisQueryMapper.selectById(step.getAnalysisQueryId());
            if (analysisQuery == null || StrUtil.isBlank(analysisQuery.getChartConfig())) {
                continue;
            }
            JSONObject item = new JSONObject();
            item.set("stepId", step.getId());
            item.set("stepIndex", step.getStepIndex());
            item.set("stepName", step.getStepName());
            item.set("analysisQuestion", step.getAnalysisQuestion());
            item.set("chartType", analysisQuery.getChartType());
            item.set("chartTitle", analysisQuery.getChartTitle());
            item.set("chartConfig", analysisQuery.getChartConfig());
            charts.add(item);
        }
        return charts;
    }

    private PromptTemplate getPromptTemplate() {
        PromptTemplate query = new PromptTemplate();
        query.setTemplateType("报告生成");
        query.setStatus("启用");
        List<PromptTemplate> list = promptTemplateMapper.selectAll(query);
        if (list.isEmpty()) {
            throw new CustomException("5015", "请先启用报告生成模板");
        }
        return list.get(0);
    }
}
