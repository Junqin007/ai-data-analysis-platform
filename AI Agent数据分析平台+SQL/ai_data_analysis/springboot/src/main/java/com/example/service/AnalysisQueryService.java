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
import com.example.utils.TokenUtils;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Service
public class AnalysisQueryService {

    @Resource
    private AnalysisQueryMapper analysisQueryMapper;
    @Resource
    private DatasetMapper datasetMapper;
    @Resource
    private DatasetTableMapper datasetTableMapper;
    @Resource
    private DatasetFieldMapper datasetFieldMapper;
    @Resource
    private MetricDefinitionMapper metricDefinitionMapper;
    @Resource
    private PromptTemplateMapper promptTemplateMapper;
    @Resource
    private AiChatService aiChatService;
    @Resource
    private AiModelSelectorService aiModelSelectorService;
    @Resource
    private JdbcTemplate jdbcTemplate;
    @Resource
    private AccessControlService accessControlService;

    public AnalysisQuery recognizeIntent(AnalysisRequest request) {
        validateRequest(request);
        Dataset dataset = getDataset(request.getDatasetId());
        AiModelConfig modelConfig = aiModelSelectorService.selectModel(request.getModelConfigId(), AiModelSelectorService.PURPOSE_TEXT);
        PromptTemplate template = getPromptTemplate("意图识别");
        User currentUser = TokenUtils.getCurrentUser();

        String prompt = template.getContent().replace("{userQuestion}", request.getQuestion());
        String aiResponse = aiChatService.chat(modelConfig, prompt);
        JSONObject jsonObject = parseJsonObject(aiResponse);

        AnalysisQuery analysisQuery = new AnalysisQuery();
        if (ObjectUtil.isNotNull(currentUser)) {
            analysisQuery.setUserId(currentUser.getId());
        }
        analysisQuery.setDatasetId(dataset.getId());
        analysisQuery.setConversationId(request.getConversationId());
        analysisQuery.setModelConfigId(modelConfig.getId());
        analysisQuery.setQuerySource(StrUtil.blankToDefault(request.getQuerySource(), "手动分析"));
        analysisQuery.setQuestion(request.getQuestion());
        analysisQuery.setIntent(jsonObject.getStr("intent"));
        analysisQuery.setIntentReason(jsonObject.getStr("reason"));
        analysisQuery.setNeedChart(toYesNo(jsonObject.get("needChart")));
        analysisQuery.setNeedSql(toYesNo(jsonObject.get("needSql")));
        analysisQuery.setRawIntentResponse(aiResponse);
        analysisQuery.setStatus("已识别");
        String now = DateUtil.now();
        analysisQuery.setCreateTime(now);
        analysisQuery.setUpdateTime(now);
        analysisQueryMapper.insert(analysisQuery);
        return analysisQueryMapper.selectById(analysisQuery.getId());
    }

    public AnalysisQuery generateSql(AnalysisRequest request) {
        AnalysisQuery analysisQuery = getReusableIntentQuery(request);
        if (ObjectUtil.isNull(analysisQuery)) {
            analysisQuery = recognizeIntent(request);
        }
        Dataset dataset = getDataset(request.getDatasetId());
        AiModelConfig modelConfig = aiModelSelectorService.selectModel(request.getModelConfigId(), AiModelSelectorService.PURPOSE_SQL);
        PromptTemplate template = getPromptTemplate("SQL生成");

        String datasetSchema = buildDatasetSchema(dataset.getId());
        String metricDefinitions = buildMetricDefinitions(dataset.getId());
        String prompt = template.getContent()
                .replace("{datasetSchema}", datasetSchema)
                .replace("{metricDefinitions}", metricDefinitions)
                .replace("{userQuestion}", request.getQuestion());

        String aiResponse = aiChatService.chat(modelConfig, prompt);
        JSONObject jsonObject = parseJsonObject(aiResponse);

        clearCorrectionArtifacts(analysisQuery);
        clearExecutionAndDownstreamArtifacts(analysisQuery);
        analysisQuery.setModelConfigId(modelConfig.getId());
        analysisQuery.setGeneratedSql(jsonObject.getStr("sql"));
        analysisQuery.setSqlReason(jsonObject.getStr("reason"));
        analysisQuery.setUsedTables(toJsonText(jsonObject.get("usedTables")));
        analysisQuery.setUsedFields(toJsonText(jsonObject.get("usedFields")));
        analysisQuery.setRawSqlResponse(aiResponse);
        analysisQuery.setStatus("已生成SQL");
        analysisQuery.setUpdateTime(DateUtil.now());
        analysisQueryMapper.updateById(analysisQuery);
        return analysisQueryMapper.selectById(analysisQuery.getId());
    }

    private AnalysisQuery getReusableIntentQuery(AnalysisRequest request) {
        if (ObjectUtil.isNull(request.getId())) {
            return null;
        }
        AnalysisQuery analysisQuery = analysisQueryMapper.selectById(request.getId());
        if (ObjectUtil.isNull(analysisQuery)) {
            return null;
        }
        boolean sameDataset = ObjectUtil.equal(analysisQuery.getDatasetId(), request.getDatasetId());
        boolean sameQuestion = StrUtil.equals(analysisQuery.getQuestion(), request.getQuestion());
        boolean sameConversation = ObjectUtil.equal(analysisQuery.getConversationId(), request.getConversationId());
        if (!sameDataset || !sameQuestion || !sameConversation) {
            return null;
        }
        if (ObjectUtil.isNotNull(request.getModelConfigId())) {
            analysisQuery.setModelConfigId(request.getModelConfigId());
        }
        return analysisQuery;
    }

    public AnalysisQuery validateAndExecute(Integer id) {
        AnalysisQuery analysisQuery = analysisQueryMapper.selectById(id);
        if (ObjectUtil.isNull(analysisQuery)) {
            throw new CustomException("5017", "分析记录不存在");
        }
        if (StrUtil.isBlank(analysisQuery.getGeneratedSql())) {
            throw new CustomException("5018", "请先生成SQL");
        }

        clearExecutionAndDownstreamArtifacts(analysisQuery);
        String safeSql;
        try {
            safeSql = validateSql(analysisQuery.getDatasetId(), analysisQuery.getGeneratedSql());
            analysisQuery.setSafeSql(safeSql);
            analysisQuery.setSafetyStatus("通过");
            analysisQuery.setSafetyMessage("SQL安全校验通过");
        } catch (CustomException e) {
            analysisQuery.setSafetyStatus("未通过");
            analysisQuery.setSafetyMessage(e.getMsg());
            analysisQuery.setStatus("校验失败");
            analysisQuery.setErrorMessage(e.getMsg());
            analysisQuery.setUpdateTime(DateUtil.now());
            analysisQueryMapper.updateById(analysisQuery);
            return analysisQueryMapper.selectById(id);
        }
        long start = System.currentTimeMillis();
        try {
            List<Map<String, Object>> result = jdbcTemplate.queryForList(safeSql);
            long end = System.currentTimeMillis();
            analysisQuery.setExecuteTime(end - start);
            analysisQuery.setResultCount(result.size());
            analysisQuery.setQueryResult(JSONUtil.toJsonStr(result));
            analysisQuery.setResultFields(buildResultFields(result));
            analysisQuery.setStatus("已执行");
            analysisQuery.setErrorMessage("");
        } catch (Exception e) {
            long end = System.currentTimeMillis();
            analysisQuery.setExecuteTime(end - start);
            analysisQuery.setStatus("执行失败");
            analysisQuery.setErrorMessage(getMostSpecificErrorMessage(e));
        }
        analysisQuery.setUpdateTime(DateUtil.now());
        analysisQueryMapper.updateById(analysisQuery);
        return analysisQueryMapper.selectById(id);
    }

    public AnalysisQuery correctSql(Integer id) {
        AnalysisQuery analysisQuery = analysisQueryMapper.selectById(id);
        if (ObjectUtil.isNull(analysisQuery)) {
            throw new CustomException("5017", "分析记录不存在");
        }
        if (StrUtil.isBlank(analysisQuery.getGeneratedSql()) || StrUtil.isBlank(analysisQuery.getErrorMessage())) {
            throw new CustomException("5019", "只有执行失败的SQL可以纠错");
        }
        AiModelConfig modelConfig = aiModelSelectorService.selectModel(null, AiModelSelectorService.PURPOSE_SQL);
        PromptTemplate template = getPromptTemplate("SQL纠错");
        String datasetSchema = buildDatasetSchema(analysisQuery.getDatasetId());
        String prompt = template.getContent()
                .replace("{originSql}", analysisQuery.getGeneratedSql())
                .replace("{errorMessage}", analysisQuery.getErrorMessage())
                .replace("{datasetSchema}", datasetSchema);
        String aiResponse = aiChatService.chat(modelConfig, prompt);
        JSONObject jsonObject = parseJsonObject(aiResponse);
        analysisQuery.setCorrectedSql(jsonObject.getStr("sql"));
        analysisQuery.setCorrectionReason(jsonObject.getStr("fixReason"));
        analysisQuery.setRawCorrectionResponse(aiResponse);
        analysisQuery.setGeneratedSql(jsonObject.getStr("sql"));
        clearExecutionAndDownstreamArtifacts(analysisQuery);
        analysisQuery.setStatus("已纠错");
        analysisQuery.setUpdateTime(DateUtil.now());
        analysisQueryMapper.updateById(analysisQuery);
        return analysisQueryMapper.selectById(id);
    }

    public AnalysisQuery recommendChart(Integer id) {
        AnalysisQuery analysisQuery = analysisQueryMapper.selectById(id);
        if (ObjectUtil.isNull(analysisQuery)) {
            throw new CustomException("5017", "分析记录不存在");
        }
        if (StrUtil.isBlank(analysisQuery.getQueryResult())) {
            throw new CustomException("5021", "请先执行SQL获取查询结果");
        }
        AiModelConfig modelConfig = aiModelSelectorService.selectModel(null, AiModelSelectorService.PURPOSE_TEXT);
        PromptTemplate template = getPromptTemplate("图表推荐");
        @SuppressWarnings("unchecked")
        List<Map<String, Object>> rows = (List<Map<String, Object>>) (List<?>)
                JSONUtil.toList(analysisQuery.getQueryResult(), Map.class);
        List<String> fields = analysisQuery.getResultFields() == null ? new ArrayList<>() : JSONUtil.toList(analysisQuery.getResultFields(), String.class);
        String resultSummary = buildResultSummary(rows, fields);
        String prompt = template.getContent()
                .replace("{userQuestion}", analysisQuery.getQuestion())
                .replace("{resultFields}", analysisQuery.getResultFields() == null ? "[]" : analysisQuery.getResultFields());
        String aiResponse = aiChatService.chat(modelConfig, prompt);
        JSONObject jsonObject = parseJsonObject(aiResponse);

        String chartType = jsonObject.getStr("chartType");
        String xField = jsonObject.getStr("xField");
        String yFields = toJsonText(jsonObject.get("yFields"));
        String chartTitle = jsonObject.getStr("title");
        String chartConfig = buildChartConfig(rows, chartType, xField, yFields, chartTitle);

        analysisQuery.setResultSummary(resultSummary);
        analysisQuery.setChartType(chartType);
        analysisQuery.setXField(xField);
        analysisQuery.setYFields(yFields);
        analysisQuery.setChartTitle(chartTitle);
        analysisQuery.setChartConfig(chartConfig);
        analysisQuery.setRawChartResponse(aiResponse);
        analysisQuery.setStatus("已推荐图表");
        analysisQuery.setUpdateTime(DateUtil.now());
        analysisQueryMapper.updateById(analysisQuery);
        return analysisQueryMapper.selectById(id);
    }

    public AnalysisQuery generateInsight(Integer id) {
        AnalysisQuery analysisQuery = analysisQueryMapper.selectById(id);
        if (ObjectUtil.isNull(analysisQuery)) {
            throw new CustomException("5017", "分析记录不存在");
        }
        if (StrUtil.isBlank(analysisQuery.getResultSummary())) {
            analysisQuery = recommendChart(id);
        }
        AiModelConfig modelConfig = aiModelSelectorService.selectModel(null, AiModelSelectorService.PURPOSE_TEXT);
        PromptTemplate insightTemplate = getPromptTemplate("数据解读");
        String prompt = insightTemplate.getContent()
                .replace("{userQuestion}", analysisQuery.getQuestion())
                .replace("{resultSummary}", analysisQuery.getResultSummary());
        String aiResponse = aiChatService.chat(modelConfig, prompt);
        String recommendedQuestions = generateRecommendedQuestions(analysisQuery, modelConfig);

        analysisQuery.setDataInsight(aiResponse);
        analysisQuery.setRecommendedQuestions(recommendedQuestions);
        analysisQuery.setRawInsightResponse(aiResponse);
        analysisQuery.setStatus("已解读");
        analysisQuery.setUpdateTime(DateUtil.now());
        analysisQueryMapper.updateById(analysisQuery);
        return analysisQueryMapper.selectById(id);
    }

    public void deleteById(Integer id) {
        analysisQueryMapper.deleteById(id);
    }

    public void deleteBatch(List<Integer> ids) {
        for (Integer id : ids) {
            analysisQueryMapper.deleteById(id);
        }
    }

    public PageInfo<AnalysisQuery> selectPage(AnalysisQuery analysisQuery, Integer pageNum, Integer pageSize) {
        Integer userId = accessControlService.currentUserIdForDataScope();
        if (userId != null) {
            analysisQuery.setUserId(userId);
        }
        PageHelper.startPage(pageNum, pageSize);
        List<AnalysisQuery> list = analysisQueryMapper.selectAll(analysisQuery);
        return PageInfo.of(list);
    }

    private void clearExecutionAndDownstreamArtifacts(AnalysisQuery analysisQuery) {
        analysisQuery.setSafeSql("");
        analysisQuery.setSafetyStatus("");
        analysisQuery.setSafetyMessage("");
        analysisQuery.setResultFields("[]");
        analysisQuery.setQueryResult("");
        analysisQuery.setResultCount(0);
        analysisQuery.setExecuteTime(0L);
        analysisQuery.setErrorMessage("");
        analysisQuery.setResultSummary("");
        analysisQuery.setChartType("");
        analysisQuery.setChartTitle("");
        analysisQuery.setXField("");
        analysisQuery.setYFields("[]");
        analysisQuery.setChartConfig("");
        analysisQuery.setDataInsight("");
        analysisQuery.setRecommendedQuestions("[]");
        analysisQuery.setRawChartResponse("");
        analysisQuery.setRawInsightResponse("");
    }

    private void clearCorrectionArtifacts(AnalysisQuery analysisQuery) {
        analysisQuery.setCorrectedSql("");
        analysisQuery.setCorrectionReason("");
        analysisQuery.setRawCorrectionResponse("");
    }

    private void validateRequest(AnalysisRequest request) {
        if (ObjectUtil.isNull(request.getDatasetId()) || StrUtil.isBlank(request.getQuestion())) {
            throw new CustomException(ResultCodeEnum.PARAM_LOST_ERROR);
        }
    }

    private Dataset getDataset(Integer datasetId) {
        Dataset dataset = datasetMapper.selectById(datasetId);
        if (ObjectUtil.isNull(dataset)) {
            throw new CustomException("5014", "数据集不存在");
        }
        return dataset;
    }

    private PromptTemplate getPromptTemplate(String templateType) {
        PromptTemplate query = new PromptTemplate();
        query.setTemplateType(templateType);
        query.setStatus("启用");
        List<PromptTemplate> list = promptTemplateMapper.selectAll(query);
        if (list.isEmpty()) {
            throw new CustomException("5015", "请先启用" + templateType + "模板");
        }
        return list.get(0);
    }

    private String buildDatasetSchema(Integer datasetId) {
        DatasetTable tableQuery = new DatasetTable();
        tableQuery.setDatasetId(datasetId);
        tableQuery.setStatus("启用");
        List<DatasetTable> tables = datasetTableMapper.selectAll(tableQuery);
        JSONArray tableArray = new JSONArray();
        for (DatasetTable table : tables) {
            JSONObject tableJson = new JSONObject();
            tableJson.set("tableName", table.getTableName());
            tableJson.set("tableComment", table.getTableComment());
            tableJson.set("relationDescription", table.getRelationDescription());

            DatasetField fieldQuery = new DatasetField();
            fieldQuery.setDatasetId(datasetId);
            fieldQuery.setTableId(table.getId());
            List<DatasetField> fields = datasetFieldMapper.selectAll(fieldQuery);
            JSONArray fieldArray = new JSONArray();
            for (DatasetField field : fields) {
                JSONObject fieldJson = new JSONObject();
                fieldJson.set("fieldName", field.getFieldName());
                fieldJson.set("fieldComment", field.getFieldComment());
                fieldJson.set("fieldType", field.getFieldType());
                fieldJson.set("semanticType", field.getSemanticType());
                fieldJson.set("businessMeaning", field.getBusinessMeaning());
                fieldJson.set("queryEnabled", field.getQueryEnabled());
                fieldJson.set("aggregateEnabled", field.getAggregateEnabled());
                fieldArray.add(fieldJson);
            }
            tableJson.set("fields", fieldArray);
            tableArray.add(tableJson);
        }
        return tableArray.toString();
    }

    private String buildMetricDefinitions(Integer datasetId) {
        MetricDefinition query = new MetricDefinition();
        query.setDatasetId(datasetId);
        query.setStatus("启用");
        List<MetricDefinition> metrics = metricDefinitionMapper.selectAll(query);
        JSONArray metricArray = new JSONArray();
        for (MetricDefinition metric : metrics) {
            JSONObject metricJson = new JSONObject();
            metricJson.set("metricName", metric.getMetricName());
            metricJson.set("metricCode", metric.getMetricCode());
            metricJson.set("metricType", metric.getMetricType());
            metricJson.set("formula", metric.getFormula());
            metricJson.set("businessMeaning", metric.getBusinessMeaning());
            metricJson.set("sqlExpression", metric.getSqlExpression());
            metricArray.add(metricJson);
        }
        return metricArray.toString();
    }

    private String validateSql(Integer datasetId, String sql) {
        String trimmedSql = StrUtil.trim(sql);
        String lowerSql = trimmedSql.toLowerCase();
        if (!lowerSql.startsWith("select")) {
            throw new CustomException("5020", "只允许执行SELECT查询");
        }
        String noStringSql = lowerSql.replaceAll("'[^']*'", "''").replaceAll("\"[^\"]*\"", "\"\"");
        if (noStringSql.contains(";")) {
            throw new CustomException("5020", "不允许执行多条SQL语句");
        }
        String[] forbiddenKeywords = {" insert ", " update ", " delete ", " drop ", " alter ", " truncate ", " create ", " replace ", " grant ", " revoke "};
        String paddedSql = " " + noStringSql + " ";
        for (String keyword : forbiddenKeywords) {
            if (paddedSql.contains(keyword)) {
                throw new CustomException("5020", "SQL包含危险关键字：" + keyword.trim());
            }
        }

        Set<String> allowedTables = getAllowedTables(datasetId);
        Set<String> sqlTables = extractTables(lowerSql);
        if (sqlTables.isEmpty()) {
            throw new CustomException("5020", "未识别到查询表");
        }
        for (String table : sqlTables) {
            if (!allowedTables.contains(table)) {
                throw new CustomException("5020", "当前数据集不允许查询表：" + table);
            }
        }
        if (!lowerSql.matches("(?s).*\\blimit\\s+\\d+.*")) {
            trimmedSql = trimmedSql + " limit 100";
        }
        return trimmedSql;
    }

    private Set<String> getAllowedTables(Integer datasetId) {
        DatasetTable query = new DatasetTable();
        query.setDatasetId(datasetId);
        query.setStatus("启用");
        List<DatasetTable> tables = datasetTableMapper.selectAll(query);
        Set<String> allowedTables = new HashSet<>();
        for (DatasetTable table : tables) {
            allowedTables.add(table.getTableName().toLowerCase());
        }
        return allowedTables;
    }

    /**
     * JdbcTemplate 的外层异常通常只有 bad SQL grammar，真正的 MySQL 错误在最内层 cause 中。
     * 保存具体错误后，页面能展示真实原因，SQL 纠错 Prompt 也能据此修正字段名或语法。
     */
    private String getMostSpecificErrorMessage(Exception exception) {
        Throwable cause = exception;
        while (cause.getCause() != null && cause.getCause() != cause) {
            cause = cause.getCause();
        }
        return StrUtil.blankToDefault(cause.getMessage(), exception.getMessage());
    }

    private Set<String> extractTables(String sql) {
        Set<String> tables = new HashSet<>();
        Matcher matcher = Pattern.compile("\\b(from|join)\\s+`?([a-zA-Z0-9_]+)`?").matcher(sql);
        while (matcher.find()) {
            tables.add(matcher.group(2).toLowerCase());
        }
        return tables;
    }

    private String buildResultFields(List<Map<String, Object>> result) {
        if (result.isEmpty()) {
            return "[]";
        }
        List<String> fields = new ArrayList<>(result.get(0).keySet());
        return JSONUtil.toJsonStr(fields);
    }

    private String buildResultSummary(List<Map<String, Object>> rows, List<String> fields) {
        JSONObject summary = new JSONObject();
        summary.set("rowCount", rows.size());
        summary.set("fields", fields);
        JSONArray samples = new JSONArray();
        int maxSample = Math.min(rows.size(), 10);
        for (int i = 0; i < maxSample; i++) {
            samples.add(rows.get(i));
        }
        summary.set("sampleRows", samples);
        JSONObject numericStats = new JSONObject();
        for (String field : fields) {
            double sum = 0;
            int count = 0;
            Double min = null;
            Double max = null;
            for (Map<String, Object> row : rows) {
                Object value = row.get(field);
                if (value instanceof Number) {
                    double number = ((Number) value).doubleValue();
                    sum += number;
                    count++;
                    min = min == null ? number : Math.min(min, number);
                    max = max == null ? number : Math.max(max, number);
                }
            }
            if (count > 0) {
                JSONObject stat = new JSONObject();
                stat.set("sum", sum);
                stat.set("avg", sum / count);
                stat.set("min", min);
                stat.set("max", max);
                numericStats.set(field, stat);
            }
        }
        summary.set("numericStats", numericStats);
        return summary.toString();
    }

    private String buildChartConfig(List<Map<String, Object>> rows, String chartType, String xField, String yFields, String chartTitle) {
        JSONArray yFieldArray = parseStringArray(yFields);
        JSONObject config = new JSONObject();
        config.set("title", new JSONObject().set("text", StrUtil.blankToDefault(chartTitle, "数据图表")));
        config.set("tooltip", new JSONObject().set("trigger", "axis"));
        config.set("legend", new JSONObject());
        if ("pie".equalsIgnoreCase(chartType) || "饼图".equals(chartType)) {
            JSONArray data = new JSONArray();
            String valueField = yFieldArray.isEmpty() ? "" : yFieldArray.getStr(0);
            for (Map<String, Object> row : rows) {
                data.add(new JSONObject().set("name", row.get(xField)).set("value", row.get(valueField)));
            }
            JSONArray series = new JSONArray();
            series.add(new JSONObject().set("type", "pie").set("radius", "60%").set("data", data));
            config.set("series", series);
            return config.toString();
        }

        JSONArray xData = new JSONArray();
        for (Map<String, Object> row : rows) {
            xData.add(row.get(xField));
        }
        config.set("xAxis", new JSONObject().set("type", "category").set("data", xData));
        config.set("yAxis", new JSONObject().set("type", "value"));
        JSONArray series = new JSONArray();
        for (int i = 0; i < yFieldArray.size(); i++) {
            String field = yFieldArray.getStr(i);
            JSONArray values = new JSONArray();
            for (Map<String, Object> row : rows) {
                values.add(row.get(field));
            }
            String type = "line".equalsIgnoreCase(chartType) || "折线图".equals(chartType) ? "line" : "bar";
            series.add(new JSONObject().set("name", field).set("type", type).set("data", values));
        }
        config.set("series", series);
        return config.toString();
    }

    private JSONArray parseStringArray(String text) {
        if (StrUtil.isBlank(text)) {
            return new JSONArray();
        }
        try {
            Object value = JSONUtil.parse(text);
            if (value instanceof JSONArray) {
                return (JSONArray) value;
            }
        } catch (Exception ignored) {
        }
        JSONArray array = new JSONArray();
        array.add(text);
        return array;
    }

    private String generateRecommendedQuestions(AnalysisQuery analysisQuery, AiModelConfig modelConfig) {
        String prompt = "请基于用户问题和查询结果摘要，推荐3个后续追问问题。只返回JSON数组字符串。用户问题："
                + analysisQuery.getQuestion() + "。查询结果摘要：" + analysisQuery.getResultSummary();
        try {
            return aiChatService.chat(modelConfig, prompt);
        } catch (Exception e) {
            JSONArray array = new JSONArray();
            array.add("是否按城市进一步拆分分析？");
            array.add("是否查看最近一段时间的趋势变化？");
            array.add("是否对比不同分类的表现差异？");
            return array.toString();
        }
    }

    private JSONObject parseJsonObject(String aiResponse) {
        String content = StrUtil.trim(aiResponse);
        content = StrUtil.removePrefix(content, "```json");
        content = StrUtil.removePrefix(content, "```");
        content = StrUtil.removeSuffix(content, "```");
        content = StrUtil.trim(content);
        try {
            return JSONUtil.parseObj(content);
        } catch (Exception e) {
            throw new CustomException("5016", "AI返回内容不是合法JSON：" + aiResponse);
        }
    }

    private String toYesNo(Object value) {
        if (value == null) {
            return "否";
        }
        String text = String.valueOf(value);
        return "true".equalsIgnoreCase(text) || "是".equals(text) ? "是" : "否";
    }

    private String toJsonText(Object value) {
        if (value == null) {
            return "";
        }
        if (value instanceof JSONArray || value instanceof JSONObject) {
            return value.toString();
        }
        return String.valueOf(value);
    }
}
