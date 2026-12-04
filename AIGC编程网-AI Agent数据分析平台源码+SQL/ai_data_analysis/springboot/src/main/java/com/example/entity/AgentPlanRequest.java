package com.example.entity;

public class AgentPlanRequest {
    private Integer conversationId;
    private Integer datasetId;
    private Integer modelConfigId;
    private String goal;

    public Integer getConversationId() { return conversationId; }
    public void setConversationId(Integer conversationId) { this.conversationId = conversationId; }
    public Integer getDatasetId() { return datasetId; }
    public void setDatasetId(Integer datasetId) { this.datasetId = datasetId; }
    public Integer getModelConfigId() { return modelConfigId; }
    public void setModelConfigId(Integer modelConfigId) { this.modelConfigId = modelConfigId; }
    public String getGoal() { return goal; }
    public void setGoal(String goal) { this.goal = goal; }
}
