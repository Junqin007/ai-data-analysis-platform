package com.example.mapper;

import com.example.entity.AgentExecutionStep;

import java.util.List;

public interface AgentExecutionStepMapper {
    int insert(AgentExecutionStep agentExecutionStep);
    void updateById(AgentExecutionStep agentExecutionStep);
    void deleteByPlanId(Integer planId);
    List<AgentExecutionStep> selectAll(AgentExecutionStep agentExecutionStep);
}
