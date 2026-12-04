package com.example.entity;

public class AnalysisQuery {

    private Integer id;
    private Integer userId;
    private String userName;
    private Integer conversationId;
    private Integer datasetId;
    private String datasetName;
    private Integer modelConfigId;
    private String querySource;
    private String question;
    private String intent;
    private String intentReason;
    private String needChart;
    private String needSql;
    private String generatedSql;
    private String sqlReason;
    private String usedTables;
    private String usedFields;
    private String safeSql;
    private String safetyStatus;
    private String safetyMessage;
    private String resultFields;
    private String queryResult;
    private Integer resultCount;
    private Long executeTime;
    private String errorMessage;
    private String correctedSql;
    private String correctionReason;
    private String resultSummary;
    private String chartType;
    private String chartTitle;
    private String xField;
    private String yFields;
    private String chartConfig;
    private String dataInsight;
    private String recommendedQuestions;
    private String rawIntentResponse;
    private String rawSqlResponse;
    private String rawCorrectionResponse;
    private String rawChartResponse;
    private String rawInsightResponse;
    private String status;
    private String createTime;
    private String updateTime;

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    public String getUserName() {
        return userName;
    }

    public void setUserName(String userName) {
        this.userName = userName;
    }

    public Integer getConversationId() {
        return conversationId;
    }

    public void setConversationId(Integer conversationId) {
        this.conversationId = conversationId;
    }

    public Integer getDatasetId() {
        return datasetId;
    }

    public void setDatasetId(Integer datasetId) {
        this.datasetId = datasetId;
    }

    public String getDatasetName() {
        return datasetName;
    }

    public void setDatasetName(String datasetName) {
        this.datasetName = datasetName;
    }

    public Integer getModelConfigId() {
        return modelConfigId;
    }

    public void setModelConfigId(Integer modelConfigId) {
        this.modelConfigId = modelConfigId;
    }

    public String getQuerySource() {
        return querySource;
    }

    public void setQuerySource(String querySource) {
        this.querySource = querySource;
    }

    public String getQuestion() {
        return question;
    }

    public void setQuestion(String question) {
        this.question = question;
    }

    public String getIntent() {
        return intent;
    }

    public void setIntent(String intent) {
        this.intent = intent;
    }

    public String getIntentReason() {
        return intentReason;
    }

    public void setIntentReason(String intentReason) {
        this.intentReason = intentReason;
    }

    public String getNeedChart() {
        return needChart;
    }

    public void setNeedChart(String needChart) {
        this.needChart = needChart;
    }

    public String getNeedSql() {
        return needSql;
    }

    public void setNeedSql(String needSql) {
        this.needSql = needSql;
    }

    public String getGeneratedSql() {
        return generatedSql;
    }

    public void setGeneratedSql(String generatedSql) {
        this.generatedSql = generatedSql;
    }

    public String getSqlReason() {
        return sqlReason;
    }

    public void setSqlReason(String sqlReason) {
        this.sqlReason = sqlReason;
    }

    public String getUsedTables() {
        return usedTables;
    }

    public void setUsedTables(String usedTables) {
        this.usedTables = usedTables;
    }

    public String getUsedFields() {
        return usedFields;
    }

    public void setUsedFields(String usedFields) {
        this.usedFields = usedFields;
    }

    public String getSafeSql() {
        return safeSql;
    }

    public void setSafeSql(String safeSql) {
        this.safeSql = safeSql;
    }

    public String getSafetyStatus() {
        return safetyStatus;
    }

    public void setSafetyStatus(String safetyStatus) {
        this.safetyStatus = safetyStatus;
    }

    public String getSafetyMessage() {
        return safetyMessage;
    }

    public void setSafetyMessage(String safetyMessage) {
        this.safetyMessage = safetyMessage;
    }

    public String getResultFields() {
        return resultFields;
    }

    public void setResultFields(String resultFields) {
        this.resultFields = resultFields;
    }

    public String getQueryResult() {
        return queryResult;
    }

    public void setQueryResult(String queryResult) {
        this.queryResult = queryResult;
    }

    public Integer getResultCount() {
        return resultCount;
    }

    public void setResultCount(Integer resultCount) {
        this.resultCount = resultCount;
    }

    public Long getExecuteTime() {
        return executeTime;
    }

    public void setExecuteTime(Long executeTime) {
        this.executeTime = executeTime;
    }

    public String getErrorMessage() {
        return errorMessage;
    }

    public void setErrorMessage(String errorMessage) {
        this.errorMessage = errorMessage;
    }

    public String getCorrectedSql() {
        return correctedSql;
    }

    public void setCorrectedSql(String correctedSql) {
        this.correctedSql = correctedSql;
    }

    public String getCorrectionReason() {
        return correctionReason;
    }

    public void setCorrectionReason(String correctionReason) {
        this.correctionReason = correctionReason;
    }

    public String getResultSummary() {
        return resultSummary;
    }

    public void setResultSummary(String resultSummary) {
        this.resultSummary = resultSummary;
    }

    public String getChartType() {
        return chartType;
    }

    public void setChartType(String chartType) {
        this.chartType = chartType;
    }

    public String getChartTitle() {
        return chartTitle;
    }

    public void setChartTitle(String chartTitle) {
        this.chartTitle = chartTitle;
    }

    public String getXField() {
        return xField;
    }

    public void setXField(String xField) {
        this.xField = xField;
    }

    public String getYFields() {
        return yFields;
    }

    public void setYFields(String yFields) {
        this.yFields = yFields;
    }

    public String getChartConfig() {
        return chartConfig;
    }

    public void setChartConfig(String chartConfig) {
        this.chartConfig = chartConfig;
    }

    public String getDataInsight() {
        return dataInsight;
    }

    public void setDataInsight(String dataInsight) {
        this.dataInsight = dataInsight;
    }

    public String getRecommendedQuestions() {
        return recommendedQuestions;
    }

    public void setRecommendedQuestions(String recommendedQuestions) {
        this.recommendedQuestions = recommendedQuestions;
    }

    public String getRawIntentResponse() {
        return rawIntentResponse;
    }

    public void setRawIntentResponse(String rawIntentResponse) {
        this.rawIntentResponse = rawIntentResponse;
    }

    public String getRawSqlResponse() {
        return rawSqlResponse;
    }

    public void setRawSqlResponse(String rawSqlResponse) {
        this.rawSqlResponse = rawSqlResponse;
    }

    public String getRawCorrectionResponse() {
        return rawCorrectionResponse;
    }

    public void setRawCorrectionResponse(String rawCorrectionResponse) {
        this.rawCorrectionResponse = rawCorrectionResponse;
    }

    public String getRawChartResponse() {
        return rawChartResponse;
    }

    public void setRawChartResponse(String rawChartResponse) {
        this.rawChartResponse = rawChartResponse;
    }

    public String getRawInsightResponse() {
        return rawInsightResponse;
    }

    public void setRawInsightResponse(String rawInsightResponse) {
        this.rawInsightResponse = rawInsightResponse;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getCreateTime() {
        return createTime;
    }

    public void setCreateTime(String createTime) {
        this.createTime = createTime;
    }

    public String getUpdateTime() {
        return updateTime;
    }

    public void setUpdateTime(String updateTime) {
        this.updateTime = updateTime;
    }
}
