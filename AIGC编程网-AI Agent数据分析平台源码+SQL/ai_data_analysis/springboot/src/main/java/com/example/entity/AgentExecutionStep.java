package com.example.entity;

public class AgentExecutionStep {

    private Integer id;
    private Integer planId;
    private Integer conversationId;
    private Integer datasetId;
    private Integer analysisQueryId;
    private Integer stepIndex;
    private String stepName;
    private String analysisQuestion;
    private String expectedSqlPurpose;
    private String chartSuggestion;
    private String executionStatus;
    private String outputSummary;
    private String errorMessage;
    private Long executeTime;
    private String startTime;
    private String endTime;
    private String createTime;
    private String updateTime;

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }
    public Integer getPlanId() { return planId; }
    public void setPlanId(Integer planId) { this.planId = planId; }
    public Integer getConversationId() { return conversationId; }
    public void setConversationId(Integer conversationId) { this.conversationId = conversationId; }
    public Integer getDatasetId() { return datasetId; }
    public void setDatasetId(Integer datasetId) { this.datasetId = datasetId; }
    public Integer getAnalysisQueryId() { return analysisQueryId; }
    public void setAnalysisQueryId(Integer analysisQueryId) { this.analysisQueryId = analysisQueryId; }
    public Integer getStepIndex() { return stepIndex; }
    public void setStepIndex(Integer stepIndex) { this.stepIndex = stepIndex; }
    public String getStepName() { return stepName; }
    public void setStepName(String stepName) { this.stepName = stepName; }
    public String getAnalysisQuestion() { return analysisQuestion; }
    public void setAnalysisQuestion(String analysisQuestion) { this.analysisQuestion = analysisQuestion; }
    public String getExpectedSqlPurpose() { return expectedSqlPurpose; }
    public void setExpectedSqlPurpose(String expectedSqlPurpose) { this.expectedSqlPurpose = expectedSqlPurpose; }
    public String getChartSuggestion() { return chartSuggestion; }
    public void setChartSuggestion(String chartSuggestion) { this.chartSuggestion = chartSuggestion; }
    public String getExecutionStatus() { return executionStatus; }
    public void setExecutionStatus(String executionStatus) { this.executionStatus = executionStatus; }
    public String getOutputSummary() { return outputSummary; }
    public void setOutputSummary(String outputSummary) { this.outputSummary = outputSummary; }
    public String getErrorMessage() { return errorMessage; }
    public void setErrorMessage(String errorMessage) { this.errorMessage = errorMessage; }
    public Long getExecuteTime() { return executeTime; }
    public void setExecuteTime(Long executeTime) { this.executeTime = executeTime; }
    public String getStartTime() { return startTime; }
    public void setStartTime(String startTime) { this.startTime = startTime; }
    public String getEndTime() { return endTime; }
    public void setEndTime(String endTime) { this.endTime = endTime; }
    public String getCreateTime() { return createTime; }
    public void setCreateTime(String createTime) { this.createTime = createTime; }
    public String getUpdateTime() { return updateTime; }
    public void setUpdateTime(String updateTime) { this.updateTime = updateTime; }
}
