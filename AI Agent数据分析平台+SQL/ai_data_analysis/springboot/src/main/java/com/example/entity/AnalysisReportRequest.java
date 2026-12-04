package com.example.entity;

public class AnalysisReportRequest {
    private Integer conversationId;
    private Integer planId;
    private Integer modelConfigId;

    public Integer getConversationId() { return conversationId; }
    public void setConversationId(Integer conversationId) { this.conversationId = conversationId; }
    public Integer getPlanId() { return planId; }
    public void setPlanId(Integer planId) { this.planId = planId; }
    public Integer getModelConfigId() { return modelConfigId; }
    public void setModelConfigId(Integer modelConfigId) { this.modelConfigId = modelConfigId; }
}
