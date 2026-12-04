package com.example.service;

import cn.hutool.core.date.DateUtil;
import cn.hutool.core.util.StrUtil;
import cn.hutool.json.JSONArray;
import cn.hutool.json.JSONObject;
import cn.hutool.json.JSONUtil;
import com.example.entity.*;
import com.example.exception.CustomException;
import com.example.mapper.AnalysisQueryMapper;
import com.example.mapper.AnalysisReportMapper;
import com.example.mapper.AgentExecutionStepMapper;
import com.example.mapper.AgentPlanMapper;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.CompletableFuture;

@Service
public class AgentExecutionStepService {

    @Resource
    private AgentExecutionStepMapper agentExecutionStepMapper;
    @Resource
    private AgentPlanMapper agentPlanMapper;
    @Resource
    private AnalysisQueryService analysisQueryService;
    @Resource
    private AnalysisQueryMapper analysisQueryMapper;
    @Resource
    private AnalysisReportMapper analysisReportMapper;

    public List<AgentExecutionStep> executePlan(Integer planId) {
        AgentPlan plan = agentPlanMapper.selectById(planId);
        if (plan == null) {
            throw new CustomException("5022", "分析计划不存在");
        }
        clearOldExecutionData(planId);
        JSONArray steps = JSONUtil.parseArray(plan.getPlanSteps());
        List<AgentExecutionStep> createdSteps = new ArrayList<>();
        for (int i = 0; i < steps.size(); i++) {
            JSONObject item = steps.getJSONObject(i);
            AgentExecutionStep step = new AgentExecutionStep();
            step.setPlanId(plan.getId());
            step.setConversationId(plan.getConversationId());
            step.setDatasetId(plan.getDatasetId());
            step.setStepIndex(i + 1);
            step.setStepName(item.getStr("stepName"));
            step.setAnalysisQuestion(item.getStr("analysisQuestion"));
            step.setExpectedSqlPurpose(item.getStr("expectedSqlPurpose"));
            step.setChartSuggestion(item.getStr("chartSuggestion"));
            step.setExecutionStatus("待执行");
            String now = DateUtil.now();
            step.setCreateTime(now);
            step.setUpdateTime(now);
            agentExecutionStepMapper.insert(step);
            createdSteps.add(step);
        }
        CompletableFuture.runAsync(() -> runSteps(createdSteps, plan));
        AgentExecutionStep query = new AgentExecutionStep();
        query.setPlanId(planId);
        return agentExecutionStepMapper.selectAll(query);
    }

    private void clearOldExecutionData(Integer planId) {
        AgentExecutionStep query = new AgentExecutionStep();
        query.setPlanId(planId);
        List<AgentExecutionStep> oldSteps = agentExecutionStepMapper.selectAll(query);
        for (AgentExecutionStep step : oldSteps) {
            if (step.getAnalysisQueryId() != null) {
                analysisQueryMapper.deleteById(step.getAnalysisQueryId());
            }
        }
        analysisReportMapper.deleteByPlanId(planId);
        agentExecutionStepMapper.deleteByPlanId(planId);
    }

    private void runSteps(List<AgentExecutionStep> steps, AgentPlan plan) {
        for (AgentExecutionStep step : steps) {
            runStep(step, plan);
        }
    }

    private void runStep(AgentExecutionStep step, AgentPlan plan) {
        long start = System.currentTimeMillis();
        AnalysisQuery query = null;
        step.setExecutionStatus("执行中");
        step.setStartTime(DateUtil.now());
        step.setUpdateTime(DateUtil.now());
        agentExecutionStepMapper.updateById(step);
        try {
            AnalysisRequest request = new AnalysisRequest();
            request.setConversationId(plan.getConversationId());
            request.setDatasetId(plan.getDatasetId());
            request.setQuerySource("Agent执行");
            request.setQuestion(step.getAnalysisQuestion());
            query = analysisQueryService.generateSql(request);
            step.setAnalysisQueryId(query.getId());
            query = analysisQueryService.validateAndExecute(query.getId());
            String correctionError = null;
            if (!"已执行".equals(query.getStatus())) {
                try {
                    query = analysisQueryService.correctSql(query.getId());
                    query = analysisQueryService.validateAndExecute(query.getId());
                } catch (Exception e) {
                    correctionError = e.getMessage();
                }
            }
            if (!"已执行".equals(query.getStatus())) {
                step.setExecutionStatus("执行失败");
                String executeError = StrUtil.blankToDefault(query.getErrorMessage(), query.getSafetyMessage());
                if (StrUtil.isNotBlank(correctionError)) {
                    executeError = StrUtil.blankToDefault(executeError, "SQL执行失败")
                            + "；自动纠错失败：" + correctionError;
                }
                step.setErrorMessage(executeError);
            } else {
                query = analysisQueryService.recommendChart(query.getId());
                query = analysisQueryService.generateInsight(query.getId());
                step.setExecutionStatus("已完成");
                step.setOutputSummary(query.getDataInsight());
                step.setErrorMessage("");
            }
        } catch (Exception e) {
            if (query != null) {
                step.setAnalysisQueryId(query.getId());
            }
            step.setExecutionStatus("执行失败");
            step.setErrorMessage(e.getMessage());
        }
        step.setExecuteTime(System.currentTimeMillis() - start);
        step.setEndTime(DateUtil.now());
        step.setUpdateTime(DateUtil.now());
        agentExecutionStepMapper.updateById(step);
    }

    public List<AgentExecutionStep> selectAll(AgentExecutionStep agentExecutionStep) {
        return agentExecutionStepMapper.selectAll(agentExecutionStep);
    }

}
