package com.example.config;

import jakarta.annotation.Resource;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

@Component
public class DatabasePatchRunner implements ApplicationRunner {

    @Resource
    private JdbcTemplate jdbcTemplate;

    @Override
    public void run(ApplicationArguments args) {
        patchAiModelConfig();
        patchAnalysisQuery();
        patchAgentExecutionStep();
        patchDatasetRelationDescription();
    }

    private void patchAiModelConfig() {
        if (!columnExists("ai_model_config", "model_purpose")) {
            jdbcTemplate.execute("alter table ai_model_config add column model_purpose varchar(50) default '通用模型' comment '模型用途：通用模型/文本分析/SQL分析/报告生成' after provider");
        }
        if (!indexExists("ai_model_config", "idx_ai_model_config_purpose")) {
            jdbcTemplate.execute("alter table ai_model_config add key idx_ai_model_config_purpose (model_purpose)");
        }
        jdbcTemplate.update("update ai_model_config set model_purpose = 'SQL分析' where config_name like '%SQL%' or config_name like '%sql%'");
        jdbcTemplate.update("update ai_model_config set model_purpose = '文本分析' where config_name like '%文本%'");
        jdbcTemplate.update("update ai_model_config set model_purpose = '通用模型' where model_purpose is null or model_purpose = ''");
    }

    private void patchAnalysisQuery() {
        if (!columnExists("analysis_query", "query_source")) {
            jdbcTemplate.execute("alter table analysis_query add column query_source varchar(50) default '手动分析' comment '分析来源：手动分析/Agent执行' after model_config_id");
        }
        if (!indexExists("analysis_query", "idx_analysis_query_source")) {
            jdbcTemplate.execute("alter table analysis_query add key idx_analysis_query_source (query_source)");
        }
        jdbcTemplate.update("update analysis_query set query_source = 'Agent执行' where id in (select analysis_query_id from agent_execution_step where analysis_query_id is not null)");
        jdbcTemplate.update("update analysis_query set query_source = '手动分析' where query_source is null or query_source = ''");
    }

    private void patchAgentExecutionStep() {
        jdbcTemplate.update("delete ar from analysis_report ar where exists (select 1 from agent_execution_step aes join analysis_query aq on aq.id = aes.analysis_query_id where aes.plan_id = ar.plan_id and aes.execution_status = '已完成' and aq.status in ('校验失败', '执行失败'))");
        jdbcTemplate.update("update agent_execution_step aes join analysis_query aq on aq.id = aes.analysis_query_id set aes.execution_status = '执行失败', aes.output_summary = null, aes.error_message = coalesce(nullif(aq.error_message, ''), nullif(aq.safety_message, ''), 'SQL未执行成功') where aes.execution_status = '已完成' and aq.status in ('校验失败', '执行失败')");
    }

    /**
     * 早期初始化数据只写了“通过 user_id 关联”，没有说明两边真实字段名不同。
     * Text-to-SQL 因此可能生成不存在的 biz_user.user_id；这里修正项目内置电商数据集的旧元数据。
     */
    private void patchDatasetRelationDescription() {
        jdbcTemplate.update("update dataset_table set relation_description = ? "
                        + "where dataset_id = 1 and table_name = 'biz_order' "
                        + "and relation_description = ?",
                "通过 biz_order.order_no = biz_order_item.order_no 关联订单明细；通过 biz_order.user_id = biz_user.id 关联用户。",
                "和 biz_order_item 通过 order_no 关联，和 biz_user 通过 user_id 关联。");
        jdbcTemplate.update("update dataset_table set relation_description = ? "
                        + "where dataset_id = 1 and table_name = 'biz_order_item' "
                        + "and relation_description = ?",
                "通过 biz_order_item.order_no = biz_order.order_no 关联订单主表。",
                "每条记录表示订单中的一个商品明细，和 biz_order 通过 order_no 关联。");
        jdbcTemplate.update("update dataset_table set relation_description = ? "
                        + "where dataset_id = 1 and table_name = 'biz_user' "
                        + "and relation_description = ?",
                "通过 biz_user.id = biz_order.user_id 关联订单主表，用于分析用户城市、等级和来源渠道。",
                "和 biz_order 通过 user_id 关联，用于分析用户城市、等级和来源渠道。");
    }

    private boolean columnExists(String tableName, String columnName) {
        Integer count = jdbcTemplate.queryForObject(
                "select count(*) from information_schema.columns where table_schema = database() and table_name = ? and column_name = ?",
                Integer.class,
                tableName,
                columnName
        );
        return count != null && count > 0;
    }

    private boolean indexExists(String tableName, String indexName) {
        Integer count = jdbcTemplate.queryForObject(
                "select count(*) from information_schema.statistics where table_schema = database() and table_name = ? and index_name = ?",
                Integer.class,
                tableName,
                indexName
        );
        return count != null && count > 0;
    }
}
