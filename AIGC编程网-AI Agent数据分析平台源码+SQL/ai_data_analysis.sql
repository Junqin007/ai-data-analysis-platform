/*
 Navicat Premium Dump SQL

 Source Server         : localhost
 Source Server Type    : MySQL
 Source Server Version : 80040 (8.0.40)
 Source Host           : localhost:3306
 Source Schema         : ai_data_analysis

 Target Server Type    : MySQL
 Target Server Version : 80040 (8.0.40)
 File Encoding         : 65001

 Date: 22/07/2026 17:53:40
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for agent_execution_step
-- ----------------------------
DROP TABLE IF EXISTS `agent_execution_step`;
CREATE TABLE `agent_execution_step`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `plan_id` int NULL DEFAULT NULL COMMENT '计划ID',
  `conversation_id` int NULL DEFAULT NULL COMMENT '会话ID',
  `dataset_id` int NULL DEFAULT NULL COMMENT '数据集ID',
  `analysis_query_id` int NULL DEFAULT NULL COMMENT '分析记录ID',
  `step_index` int NULL DEFAULT NULL COMMENT '步骤序号',
  `step_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '步骤名称',
  `analysis_question` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '分析问题',
  `expected_sql_purpose` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT 'SQL目的',
  `chart_suggestion` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '建议图表',
  `execution_status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '执行状态',
  `output_summary` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '输出摘要',
  `error_message` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '错误信息',
  `execute_time` bigint NULL DEFAULT NULL COMMENT '执行耗时毫秒',
  `start_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '开始时间',
  `end_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '结束时间',
  `create_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建时间',
  `update_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_agent_execution_step_plan_id`(`plan_id` ASC) USING BTREE,
  INDEX `idx_agent_execution_step_conversation_id`(`conversation_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 21 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = 'Agent执行步骤表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of agent_execution_step
-- ----------------------------
INSERT INTO `agent_execution_step` VALUES (16, 2, 1, 1, 20, 1, '整体销售趋势分析', '电商平台的整体销售趋势如何？销售额和订单数随时间如何变化？', '按支付时间（如日、周、月）聚合，计算销售额和订单数，观察趋势。', '折线图展示销售额和订单数随时间的变化趋势', '已完成', '好的，这是根据您提供的查询结果生成的数据解读报告。\n\n---\n\n### **数据解读报告：电商平台销售趋势分析**\n\n**核心结论：**\n在2026年6月1日至6月10日期间，电商平台每日订单数稳定在1单，但销售额波动剧烈。这表明平台目前处于**低流量、高客单价波动**的运营状态，整体销售规模极小，尚未形成稳定的销售模式。\n\n**关键数据：**\n*   **总销售额：** 5,381元\n*   **总订单数：** 12单\n*   **日均销售额：** 约448.42元\n*   **日均订单数：** 1单\n*   **最高单日销售额：** 1,046元（6月9日）\n*   **最低单日销售额：** 76元（6月6日）\n\n**异常点分析：**\n1.  **订单数异常稳定：** 每日订单数均为1单，这是最显著的数据特征。这种极低且恒定的订单量不符合正常电商平台的销售规律，可能原因包括：数据采样问题、平台处于测试阶段、或仅有极少数忠实客户在持续下单。\n2.  **销售额剧烈波动：** 在订单数恒定的情况下，销售额从76元到1,046元不等，波动幅度高达13.7倍。这直接说明**客单价极不稳定**，销售完全依赖于单笔订单的金额大小，而非客户数量的增长。\n3.  **数据样本量过小：** 10天内仅12笔订单，任何单笔大额订单（如6月9日的1,046元）都会对整体趋势产生决定性影响，导致分析结论的可靠性较低。\n\n**业务建议：**\n1.  **首要任务：核实数据源与业务现状。** 请立即确认数据采集是否完整、准确。如果数据无误，需评估当前平台是否处于“内测”或“冷启动”阶段，并明确当前的核心业务目标（是测试功能、积累种子用户，还是正式运营）。\n2.  **聚焦用户增长，而非销售额波动。** 当前最核心的问题是“没有订单量”。建议立即启动拉新活动，例如：新用户专享优惠、分享有礼、社交媒体引流等，目标是先将日均订单数从1单提升至两位数。\n3.  **分析客单价构成，制定定价策略。** 针对销售额剧烈波动，需分析高客单价（如1,046元）和低客单价（如76元）订单的商品构成。如果高客单价商品是核心利润来源，可考虑推出“满减”或“组合套餐”来稳定并提升客单价；如果低客单价商品是引流品，则需加大推广力度。\n4.  **建立数据监控看板。** 建议增加对“访客数”、“转化率”、“新老客户占比”等核心流量指标的监控，以便更全面地诊断问题，而不仅仅是观察销售结果。', NULL, 11057, '2026-07-22 16:57:53', '2026-07-22 16:58:04', '2026-07-22 16:57:53', '2026-07-22 16:58:04');
INSERT INTO `agent_execution_step` VALUES (17, 2, 1, 1, 21, 2, '商品分类销售分析', '哪些商品分类的销售额和订单数表现最好？', '关联biz_order和biz_order_item表，按category_name分组，计算销售额和订单数。', '柱状图展示各分类的销售额和订单数', '已完成', '好的，根据您提供的查询结果，以下是为您生成的数据解读报告。\n\n---\n\n### **数据解读报告：商品分类销售表现分析**\n\n**核心结论：**\n在本次分析的商品分类中，**“智能设备”** 在销售额和订单数上均表现最为突出，是绝对的明星品类。**“运动户外”** 和 **“数码配件”** 紧随其后，销售额表现良好，但订单数略逊于智能设备。**“美妆个护”** 虽然订单数与智能设备持平，但销售额最低，显示出其客单价较低的特征。\n\n**关键数据：**\n1.  **销售额冠军：** **“智能设备”** 以 **2,484元** 的销售额位居榜首，远超其他品类，占总销售额的 **38.3%** (2484/6479)。\n2.  **订单数冠军：** **“智能设备”** 与 **“美妆个护”** 并列第一，均产生了 **3笔** 订单。但智能设备的销售额是美妆个护的 **6.9倍**，显示出其极高的客单价。\n3.  **销售额第二梯队：** **“运动户外”** (1,770元) 和 **“数码配件”** (1,418元) 销售额均超过千元，是重要的收入来源。\n4.  **平均表现：** 所有品类的平均销售额为 **1,295.8元**，平均订单数为 **2.4笔**。智能设备、运动户外和数码配件均高于平均销售额。\n\n**异常点分析：**\n1.  **“美妆个护”的“高订单低销售额”现象：** 该品类订单数最高（3笔），但销售额却最低（360元）。这表明其商品单价极低（平均每单仅120元），可能存在大量低价促销或小样销售的情况，虽然能带来流量和订单量，但对整体销售额贡献有限。\n2.  **“食品饮品”的订单效率偏低：** 该品类有2笔订单，但销售额仅为447元，平均每单223.5元。与“数码配件”（平均每单709元）和“运动户外”（平均每单885元）相比，其单笔订单价值明显偏低，可能存在打包销售或高单价商品销售不足的问题。\n\n**业务建议：**\n1.  **聚焦核心品类，加大投入：** 将更多营销资源、库存和推广预算倾斜至 **“智能设备”** 品类，该品类是当前最核心的增长引擎。可尝试通过捆绑销售、会员专享价等方式进一步提升其订单量。\n2.  **优化“美妆个护”的销售策略：** 针对其“高订单低销售额”的特点，建议：\n    *   **提升客单价：** 推出“满减”、“加价购”或“组合套装”活动，引导用户购买更高价值或更多数量的商品。\n    *   **调整选品：** 引入或主推中高端、高客单价的美妆个护产品，改善品类利润结构。\n3.  **挖掘“运动户外”与“数码配件”潜力：** 这两个品类销售额表现良好，但订单数仍有提升空间。建议通过内容营销（如运动教程、数码产品测评）、限时折扣或关联推荐（如购买智能设备推荐配件）来刺激更多购买。\n4.  **审视“食品饮品”的定价与组合：** 分析其订单构成，若多为低价商品，可考虑引入高价值商品（如进口食品、礼盒装）或优化现有商品的定价策略，以提高单笔订单价值。', NULL, 11584, '2026-07-22 16:58:04', '2026-07-22 16:58:15', '2026-07-22 16:57:53', '2026-07-22 16:58:15');
INSERT INTO `agent_execution_step` VALUES (18, 2, 1, 1, 22, 3, '城市销售分布分析', '不同城市的销售贡献如何？哪些城市是主要市场？', '按city分组，计算销售额和订单数，并计算客单价。', '地图或条形图展示各城市的销售额和订单数', '已完成', '好的，这是根据您提供的查询结果生成的数据解读。\n\n---\n\n### **数据解读：不同城市销售贡献分析**\n\n#### **核心结论**\n1.  **销售高度集中**：**广州、深圳、杭州**三座城市贡献了总销售额的**79%**，是当前的核心市场。\n2.  **客单价差异显著**：各城市客单价差异巨大，广州的客单价（972.5元）是成都（116元）的**8.4倍**，表明不同城市的消费能力和产品偏好存在明显分层。\n3.  **订单量均等**：所有城市的订单数量均为2单，说明当前销售表现主要由**客单价驱动**，而非订单数量。\n\n#### **关键数据**\n*   **总销售额**：5,381元（6个城市，12笔订单）\n*   **主要市场（Top 3）**：\n    *   **广州**：销售额1,945元（占比36.1%），客单价972.5元（最高）\n    *   **深圳**：销售额1,268元（占比23.6%），客单价634元\n    *   **杭州**：销售额1,049元（占比19.5%），客单价524.5元\n*   **次要市场**：\n    *   **北京**：销售额447元（占比8.3%），客单价223.5元\n    *   **上海**：销售额440元（占比8.2%），客单价220元\n    *   **成都**：销售额232元（占比4.3%），客单价116元（最低）\n\n#### **异常点**\n*   **订单数量异常均等**：所有城市订单数均为2单，这在实际业务中极不寻常。可能原因包括：数据采样偏差、统计周期极短、或数据源仅展示了部分样本。**建议核实数据源**，确认是否遗漏了订单量更大的城市或时间段。\n*   **客单价断层**：广州的客单价（972.5元）远高于其他城市，几乎是第二名深圳（634元）的1.5倍。需排查广州是否存在高价值订单（如大客户采购）或特殊促销活动，导致数据异常偏高。\n\n#### **业务建议**\n1.  **聚焦核心市场，深挖增长潜力**：\n    *   **广州、深圳、杭州**是当前销售主力。建议针对这三个城市制定精细化运营策略，例如：分析高客单价订单的商品构成，推出针对性的高端产品或组合套餐；增加本地化营销活动，提升复购率。\n2.  **评估并激活潜力市场**：\n    *   **北京、上海**销售额相近，但客单价偏低。建议分析这两个城市的用户画像和消费偏好，尝试推出更符合当地需求的中低价位产品或引流活动，以提升订单量。\n    *   **成都**销售额最低，客单价也最低。建议先进行市场调研，判断是产品匹配度问题、品牌认知度不足，还是竞争激烈。若短期内无法提升，可考虑暂缓资源投入。\n3.  **优化数据采集与监控**：\n    *   针对“订单数均等”的异常，立即检查数据采集逻辑，确保能获取到完整的、包含不同订单量的城市数据。\n    *   建立按城市、按时间维度的销售监控看板，重点关注**订单量**和**客单价**两个核心指标的变化趋势，以便及时发现异常并调整策略。', NULL, 11789, '2026-07-22 16:58:15', '2026-07-22 16:58:27', '2026-07-22 16:57:53', '2026-07-22 16:58:27');
INSERT INTO `agent_execution_step` VALUES (19, 2, 1, 1, 23, 4, '用户等级与渠道分析', '不同用户等级和来源渠道的销售表现有何差异？', '关联biz_order和biz_user表，按user_level和source_channel分组，计算销售额、订单数和客单价。', '堆叠柱状图或分组柱状图展示不同用户等级和渠道的销售额', '执行失败', NULL, 'SQL安全校验未通过', 2440, '2026-07-22 16:58:27', '2026-07-22 16:58:30', '2026-07-22 16:57:53', '2026-07-22 16:58:30');
INSERT INTO `agent_execution_step` VALUES (20, 2, 1, 1, 24, 5, '客单价分析', '整体客单价是多少？不同维度（城市、分类、用户等级）下的客单价有何差异？', '计算整体客单价，并按city、category_name、user_level分组计算客单价。', '箱线图或柱状图展示不同维度下的客单价分布', '执行失败', NULL, 'SQL执行失败', 3435, '2026-07-22 16:58:30', '2026-07-22 16:58:33', '2026-07-22 16:57:53', '2026-07-22 16:58:33');

-- ----------------------------
-- Table structure for agent_plan
-- ----------------------------
DROP TABLE IF EXISTS `agent_plan`;
CREATE TABLE `agent_plan`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `conversation_id` int NULL DEFAULT NULL COMMENT '会话ID',
  `dataset_id` int NULL DEFAULT NULL COMMENT '数据集ID',
  `model_config_id` int NULL DEFAULT NULL COMMENT '模型配置ID',
  `goal` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '分析目标',
  `plan_title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '计划标题',
  `plan_steps` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '计划步骤',
  `raw_response` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT 'AI原始响应',
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '状态',
  `create_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建时间',
  `update_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_agent_plan_conversation_id`(`conversation_id` ASC) USING BTREE,
  INDEX `idx_agent_plan_dataset_id`(`dataset_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = 'Agent分析计划表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of agent_plan
-- ----------------------------
INSERT INTO `agent_plan` VALUES (2, 1, 1, 4, '电商销售复盘分析', '电商销售复盘分析计划', '[{\"stepName\":\"整体销售趋势分析\",\"analysisQuestion\":\"电商平台的整体销售趋势如何？销售额和订单数随时间如何变化？\",\"expectedSqlPurpose\":\"按支付时间（如日、周、月）聚合，计算销售额和订单数，观察趋势。\",\"chartSuggestion\":\"折线图展示销售额和订单数随时间的变化趋势\"},{\"stepName\":\"商品分类销售分析\",\"analysisQuestion\":\"哪些商品分类的销售额和订单数表现最好？\",\"expectedSqlPurpose\":\"关联biz_order和biz_order_item表，按category_name分组，计算销售额和订单数。\",\"chartSuggestion\":\"柱状图展示各分类的销售额和订单数\"},{\"stepName\":\"城市销售分布分析\",\"analysisQuestion\":\"不同城市的销售贡献如何？哪些城市是主要市场？\",\"expectedSqlPurpose\":\"按city分组，计算销售额和订单数，并计算客单价。\",\"chartSuggestion\":\"地图或条形图展示各城市的销售额和订单数\"},{\"stepName\":\"用户等级与渠道分析\",\"analysisQuestion\":\"不同用户等级和来源渠道的销售表现有何差异？\",\"expectedSqlPurpose\":\"关联biz_order和biz_user表，按user_level和source_channel分组，计算销售额、订单数和客单价。\",\"chartSuggestion\":\"堆叠柱状图或分组柱状图展示不同用户等级和渠道的销售额\"},{\"stepName\":\"客单价分析\",\"analysisQuestion\":\"整体客单价是多少？不同维度（城市、分类、用户等级）下的客单价有何差异？\",\"expectedSqlPurpose\":\"计算整体客单价，并按city、category_name、user_level分组计算客单价。\",\"chartSuggestion\":\"箱线图或柱状图展示不同维度下的客单价分布\"}]', '{\n  \"title\": \"电商销售复盘分析计划\",\n  \"steps\": [\n    {\n      \"stepName\": \"整体销售趋势分析\",\n      \"analysisQuestion\": \"电商平台的整体销售趋势如何？销售额和订单数随时间如何变化？\",\n      \"expectedSqlPurpose\": \"按支付时间（如日、周、月）聚合，计算销售额和订单数，观察趋势。\",\n      \"chartSuggestion\": \"折线图展示销售额和订单数随时间的变化趋势\"\n    },\n    {\n      \"stepName\": \"商品分类销售分析\",\n      \"analysisQuestion\": \"哪些商品分类的销售额和订单数表现最好？\",\n      \"expectedSqlPurpose\": \"关联biz_order和biz_order_item表，按category_name分组，计算销售额和订单数。\",\n      \"chartSuggestion\": \"柱状图展示各分类的销售额和订单数\"\n    },\n    {\n      \"stepName\": \"城市销售分布分析\",\n      \"analysisQuestion\": \"不同城市的销售贡献如何？哪些城市是主要市场？\",\n      \"expectedSqlPurpose\": \"按city分组，计算销售额和订单数，并计算客单价。\",\n      \"chartSuggestion\": \"地图或条形图展示各城市的销售额和订单数\"\n    },\n    {\n      \"stepName\": \"用户等级与渠道分析\",\n      \"analysisQuestion\": \"不同用户等级和来源渠道的销售表现有何差异？\",\n      \"expectedSqlPurpose\": \"关联biz_order和biz_user表，按user_level和source_channel分组，计算销售额、订单数和客单价。\",\n      \"chartSuggestion\": \"堆叠柱状图或分组柱状图展示不同用户等级和渠道的销售额\"\n    },\n    {\n      \"stepName\": \"客单价分析\",\n      \"analysisQuestion\": \"整体客单价是多少？不同维度（城市、分类、用户等级）下的客单价有何差异？\",\n      \"expectedSqlPurpose\": \"计算整体客单价，并按city、category_name、user_level分组计算客单价。\",\n      \"chartSuggestion\": \"箱线图或柱状图展示不同维度下的客单价分布\"\n    }\n  ]\n}', '已生成', '2026-07-22 15:08:38', '2026-07-22 16:56:26');

-- ----------------------------
-- Table structure for ai_model_config
-- ----------------------------
DROP TABLE IF EXISTS `ai_model_config`;
CREATE TABLE `ai_model_config`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `config_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '配置名称',
  `provider` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '模型服务商',
  `model_purpose` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT '通用模型' COMMENT '模型用途：通用模型/文本分析/SQL分析/报告生成',
  `base_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '接口地址',
  `api_key` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'API Key',
  `model_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '模型名称',
  `temperature` decimal(4, 2) NULL DEFAULT NULL COMMENT '温度',
  `max_tokens` int NULL DEFAULT NULL COMMENT '最大Token',
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '状态',
  `sort` int NULL DEFAULT NULL COMMENT '排序',
  `create_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建时间',
  `update_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_ai_model_config_name`(`config_name` ASC) USING BTREE,
  INDEX `idx_ai_model_config_status`(`status` ASC) USING BTREE,
  INDEX `idx_ai_model_config_purpose`(`model_purpose` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = 'AI模型配置表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of ai_model_config
-- ----------------------------
INSERT INTO `ai_model_config` VALUES (1, '默认文本分析模型', 'DeepSeek', '文本分析', 'https://api.deepseek.com', NULL, 'deepseek-chat', 0.20, 2000, '启用', 1, '2026-06-25 11:00:00', '2026-07-21 17:21:13');
INSERT INTO `ai_model_config` VALUES (2, 'SQL生成模型', 'DeepSeek', 'SQL分析', 'https://api.deepseek.com', NULL, 'deepseek-chat', 0.10, 3000, '启用', 2, '2026-06-25 11:00:00', '2026-07-21 17:21:10');
INSERT INTO `ai_model_config` VALUES (3, '报告生成模型', 'DeepSeek', '报告生成', 'https://api.deepseek.com', NULL, 'deepseek-chat', 0.20, 2000, '启用', 1, '2026-07-22 14:43:44', '2026-07-22 14:50:32');
INSERT INTO `ai_model_config` VALUES (4, '通用模型', 'DeepSeek', '通用模型', 'https://api.deepseek.com', NULL, 'deepseek-chat', 0.20, 2000, '启用', 1, '2026-07-22 14:49:32', '2026-07-22 14:50:14');

-- ----------------------------
-- Table structure for analysis_conversation
-- ----------------------------
DROP TABLE IF EXISTS `analysis_conversation`;
CREATE TABLE `analysis_conversation`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` int NULL DEFAULT NULL COMMENT '用户ID',
  `dataset_id` int NULL DEFAULT NULL COMMENT '数据集ID',
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '会话标题',
  `goal` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '分析目标',
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '状态',
  `create_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建时间',
  `update_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_analysis_conversation_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_analysis_conversation_dataset_id`(`dataset_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '多轮分析会话表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of analysis_conversation
-- ----------------------------
INSERT INTO `analysis_conversation` VALUES (1, 1, 1, '电商销售复盘分析', '分析销售额、城市、商品分类和渠道表现', '进行中', '2026-07-21 17:37:56', '2026-07-21 17:37:56');

-- ----------------------------
-- Table structure for analysis_query
-- ----------------------------
DROP TABLE IF EXISTS `analysis_query`;
CREATE TABLE `analysis_query`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` int NULL DEFAULT NULL COMMENT '用户ID',
  `conversation_id` int NULL DEFAULT NULL COMMENT '会话ID',
  `dataset_id` int NULL DEFAULT NULL COMMENT '数据集ID',
  `model_config_id` int NULL DEFAULT NULL COMMENT '模型配置ID',
  `query_source` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT '手动分析' COMMENT '分析来源：手动分析/Agent执行',
  `question` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '用户问题',
  `intent` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '分析意图',
  `intent_reason` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '意图说明',
  `need_chart` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '是否需要图表',
  `need_sql` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '是否需要SQL',
  `generated_sql` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '生成SQL',
  `sql_reason` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT 'SQL说明',
  `used_tables` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '使用表',
  `used_fields` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '使用字段',
  `safe_sql` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '安全SQL',
  `safety_status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '安全校验状态',
  `safety_message` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '安全校验说明',
  `result_fields` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '结果字段',
  `query_result` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '查询结果',
  `result_count` int NULL DEFAULT NULL COMMENT '结果条数',
  `execute_time` bigint NULL DEFAULT NULL COMMENT '执行耗时毫秒',
  `error_message` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '错误信息',
  `corrected_sql` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '纠错SQL',
  `correction_reason` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '纠错说明',
  `result_summary` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '结果摘要',
  `chart_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '图表类型',
  `chart_title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '图表标题',
  `x_field` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'X轴字段',
  `y_fields` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT 'Y轴字段',
  `chart_config` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '图表配置',
  `data_insight` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '数据解读',
  `recommended_questions` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '推荐追问',
  `raw_intent_response` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '意图识别原始响应',
  `raw_sql_response` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT 'SQL生成原始响应',
  `raw_correction_response` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT 'SQL纠错原始响应',
  `raw_chart_response` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '图表推荐原始响应',
  `raw_insight_response` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '数据解读原始响应',
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '状态',
  `create_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建时间',
  `update_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_analysis_query_conversation_id`(`conversation_id` ASC) USING BTREE,
  INDEX `idx_analysis_query_dataset_id`(`dataset_id` ASC) USING BTREE,
  INDEX `idx_analysis_query_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_analysis_query_status`(`status` ASC) USING BTREE,
  INDEX `idx_analysis_query_source`(`query_source` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 25 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = 'AI分析查询记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of analysis_query
-- ----------------------------
INSERT INTO `analysis_query` VALUES (12, 1, 1, 1, 1, 'Agent执行', '哪些用户贡献了最高的销售额？', 'top_n_analysis', '用户询问哪些用户贡献了最高的销售额，属于识别排名靠前的实体（用户）并基于销售额指标进行排序分析。', '是', '是', 'SELECT u.user_id, SUM(o.pay_amount) AS total_sales FROM biz_order o JOIN biz_user u ON o.user_id = u.user_id GROUP BY u.user_id ORDER BY total_sales DESC LIMIT 100', '用户问题要求找出贡献最高销售额的用户，需要关联biz_order和biz_user表，按用户分组计算支付金额总和，并按降序排列。', '[\"biz_order\",\"biz_user\"]', '[\"pay_amount\",\"user_id\"]', 'SELECT u.user_id, SUM(o.pay_amount) AS total_sales FROM biz_order o JOIN biz_user u ON o.user_id = u.user_id GROUP BY u.user_id ORDER BY total_sales DESC LIMIT 100', '通过', 'SQL安全校验通过', NULL, NULL, NULL, 1, 'StatementCallback; bad SQL grammar [SELECT u.user_id, SUM(o.pay_amount) AS total_sales FROM biz_order o JOIN biz_user u ON o.user_id = u.user_id GROUP BY u.user_id ORDER BY total_sales DESC LIMIT 100]', 'SELECT u.user_id, SUM(o.pay_amount) AS total_sales FROM biz_order o JOIN biz_user u ON o.user_id = u.user_id GROUP BY u.user_id ORDER BY total_sales DESC LIMIT 100', '原始SQL语法正确，错误信息中的limit关键字小写是MySQL兼容写法，无需修改。', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '{\n  \"intent\": \"top_n_analysis\",\n  \"reason\": \"用户询问哪些用户贡献了最高的销售额，属于识别排名靠前的实体（用户）并基于销售额指标进行排序分析。\",\n  \"needChart\": true,\n  \"needSql\": true\n}', '{\n  \"sql\": \"SELECT u.user_id, SUM(o.pay_amount) AS total_sales FROM biz_order o JOIN biz_user u ON o.user_id = u.user_id GROUP BY u.user_id ORDER BY total_sales DESC\",\n  \"reason\": \"用户问题要求找出贡献最高销售额的用户，需要关联biz_order和biz_user表，按用户分组计算支付金额总和，并按降序排列。\",\n  \"usedTables\": [\"biz_order\", \"biz_user\"],\n  \"usedFields\": [\"pay_amount\", \"user_id\"]\n}', '{\n  \"sql\": \"SELECT u.user_id, SUM(o.pay_amount) AS total_sales FROM biz_order o JOIN biz_user u ON o.user_id = u.user_id GROUP BY u.user_id ORDER BY total_sales DESC LIMIT 100\",\n  \"fixReason\": \"原始SQL语法正确，错误信息中的limit关键字小写是MySQL兼容写法，无需修改。\"\n}', NULL, NULL, '执行失败', '2026-07-22 14:09:20', '2026-07-22 14:24:04');
INSERT INTO `analysis_query` VALUES (19, 1, 1, 1, 1, '手动分析', '不同分类的销售额分析', 'aggregation', '用户需要按分类对销售额进行汇总分析，属于聚合统计类问题', '是', '是', 'SELECT i.category_name, SUM(o.pay_amount) AS sales_amount FROM biz_order o JOIN biz_order_item i ON o.order_no = i.order_no GROUP BY i.category_name', '需要按商品分类统计销售额，销售额定义为支付金额求和，因此从biz_order取pay_amount，从biz_order_item取category_name，通过order_no关联，按category_name分组聚合。', '[\"biz_order\",\"biz_order_item\"]', '[\"pay_amount\",\"category_name\"]', 'SELECT i.category_name, SUM(o.pay_amount) AS sales_amount FROM biz_order o JOIN biz_order_item i ON o.order_no = i.order_no GROUP BY i.category_name limit 100', '通过', 'SQL安全校验通过', '[\"category_name\",\"sales_amount\"]', '[{\"category_name\":\"数码配件\",\"sales_amount\":1418},{\"category_name\":\"美妆个护\",\"sales_amount\":360},{\"category_name\":\"智能设备\",\"sales_amount\":2484},{\"category_name\":\"食品饮品\",\"sales_amount\":447},{\"category_name\":\"运动户外\",\"sales_amount\":1770}]', 5, 14, '', NULL, NULL, '{\"rowCount\":5,\"fields\":[\"category_name\",\"sales_amount\"],\"sampleRows\":[{\"category_name\":\"数码配件\",\"sales_amount\":1418},{\"category_name\":\"美妆个护\",\"sales_amount\":360},{\"category_name\":\"智能设备\",\"sales_amount\":2484},{\"category_name\":\"食品饮品\",\"sales_amount\":447},{\"category_name\":\"运动户外\",\"sales_amount\":1770}],\"numericStats\":{\"sales_amount\":{\"sum\":6479,\"avg\":1295.8,\"min\":360,\"max\":2484}}}', 'bar', '不同分类的销售额分析', 'category_name', '[\"sales_amount\"]', '{\"title\":{\"text\":\"不同分类的销售额分析\"},\"tooltip\":{\"trigger\":\"axis\"},\"legend\":{},\"xAxis\":{\"type\":\"category\",\"data\":[\"数码配件\",\"美妆个护\",\"智能设备\",\"食品饮品\",\"运动户外\"]},\"yAxis\":{\"type\":\"value\"},\"series\":[{\"name\":\"sales_amount\",\"type\":\"bar\",\"data\":[1418,360,2484,447,1770]}]}', '好的，这是根据您提供的查询结果生成的数据解读。\n\n---\n\n### **数据解读：不同分类销售额分析**\n\n#### **核心结论**\n各商品分类的销售额呈现显著的两极分化态势。**智能设备**和**运动户外**是绝对的核心收入来源，两者合计贡献了总销售额的65.6%。相比之下，**美妆个护**和**食品饮品**的销售额明显偏低，属于待提升的弱势品类。\n\n#### **关键数据**\n*   **总销售额**：6,479 元\n*   **平均销售额**：1,295.8 元\n*   **头部品类**：\n    *   **智能设备**：销售额最高，达 **2,484 元**，占总销售额的 **38.3%**。\n    *   **运动户外**：销售额 **1,770 元**，占总销售额的 **27.3%**。\n*   **腰部品类**：\n    *   **数码配件**：销售额 **1,418 元**，占总销售额的 **21.9%**。\n*   **尾部品类**：\n    *   **食品饮品**：销售额 **447 元**，占总销售额的 **6.9%**。\n    *   **美妆个护**：销售额最低，仅 **360 元**，占总销售额的 **5.6%**。\n\n#### **异常点**\n*   **品类间差距巨大**：销售额最高的“智能设备”与最低的“美妆个护”之间，差距高达 **2,124 元**，前者是后者的 **6.9 倍**。这种巨大的鸿沟表明资源分配或市场需求存在严重不均衡。\n*   **“美妆个护”表现异常低迷**：作为常见的快消品类，其销售额（360元）远低于整体平均水平（1,295.8元），甚至低于“食品饮品”（447元），属于明显的弱势品类，可能存在产品、定价或推广策略上的问题。\n\n#### **业务建议**\n1.  **巩固优势品类**：针对 **智能设备** 和 **运动户外** 这两个核心品类，应继续加大资源投入，例如增加SKU、优化供应链、进行精准营销，以维持并扩大其领先优势。\n2.  **诊断并激活弱势品类**：立即对 **美妆个护** 和 **食品饮品** 进行深入分析。建议从以下角度排查：\n    *   **产品层面**：产品是否具有竞争力？价格是否合理？品类是否齐全？\n    *   **流量层面**：这两个品类的曝光和引流是否足够？是否缺乏有效的促销活动？\n    *   **用户层面**：目标用户画像是否清晰？用户需求是否未被满足？\n    *   **运营层面**：是否存在库存不足、页面展示不佳等问题？\n3.  **探索交叉销售机会**：分析购买“智能设备”或“运动户外”的用户，是否同时购买了“数码配件”或“食品饮品”？可以尝试设计“买大件送小件”或“关联推荐”等策略，利用头部品类带动弱势品类的销售。', '[\"不同分类的销售额占比如何？\", \"销售额最高的分类（智能设备）具体由哪些子类构成？\", \"不同分类的销售额随时间（如按月）变化趋势是怎样的？\"]', '{\n  \"intent\": \"aggregation\",\n  \"reason\": \"用户需要按分类对销售额进行汇总分析，属于聚合统计类问题\",\n  \"needChart\": true,\n  \"needSql\": true\n}', '{\n  \"sql\": \"SELECT i.category_name, SUM(o.pay_amount) AS sales_amount FROM biz_order o JOIN biz_order_item i ON o.order_no = i.order_no GROUP BY i.category_name\",\n  \"reason\": \"需要按商品分类统计销售额，销售额定义为支付金额求和，因此从biz_order取pay_amount，从biz_order_item取category_name，通过order_no关联，按category_name分组聚合。\",\n  \"usedTables\": [\"biz_order\", \"biz_order_item\"],\n  \"usedFields\": [\"pay_amount\", \"category_name\"]\n}', NULL, '{\"chartType\": \"bar\", \"xField\": \"category_name\", \"yFields\": [\"sales_amount\"], \"title\": \"不同分类的销售额分析\"}', '好的，这是根据您提供的查询结果生成的数据解读。\n\n---\n\n### **数据解读：不同分类销售额分析**\n\n#### **核心结论**\n各商品分类的销售额呈现显著的两极分化态势。**智能设备**和**运动户外**是绝对的核心收入来源，两者合计贡献了总销售额的65.6%。相比之下，**美妆个护**和**食品饮品**的销售额明显偏低，属于待提升的弱势品类。\n\n#### **关键数据**\n*   **总销售额**：6,479 元\n*   **平均销售额**：1,295.8 元\n*   **头部品类**：\n    *   **智能设备**：销售额最高，达 **2,484 元**，占总销售额的 **38.3%**。\n    *   **运动户外**：销售额 **1,770 元**，占总销售额的 **27.3%**。\n*   **腰部品类**：\n    *   **数码配件**：销售额 **1,418 元**，占总销售额的 **21.9%**。\n*   **尾部品类**：\n    *   **食品饮品**：销售额 **447 元**，占总销售额的 **6.9%**。\n    *   **美妆个护**：销售额最低，仅 **360 元**，占总销售额的 **5.6%**。\n\n#### **异常点**\n*   **品类间差距巨大**：销售额最高的“智能设备”与最低的“美妆个护”之间，差距高达 **2,124 元**，前者是后者的 **6.9 倍**。这种巨大的鸿沟表明资源分配或市场需求存在严重不均衡。\n*   **“美妆个护”表现异常低迷**：作为常见的快消品类，其销售额（360元）远低于整体平均水平（1,295.8元），甚至低于“食品饮品”（447元），属于明显的弱势品类，可能存在产品、定价或推广策略上的问题。\n\n#### **业务建议**\n1.  **巩固优势品类**：针对 **智能设备** 和 **运动户外** 这两个核心品类，应继续加大资源投入，例如增加SKU、优化供应链、进行精准营销，以维持并扩大其领先优势。\n2.  **诊断并激活弱势品类**：立即对 **美妆个护** 和 **食品饮品** 进行深入分析。建议从以下角度排查：\n    *   **产品层面**：产品是否具有竞争力？价格是否合理？品类是否齐全？\n    *   **流量层面**：这两个品类的曝光和引流是否足够？是否缺乏有效的促销活动？\n    *   **用户层面**：目标用户画像是否清晰？用户需求是否未被满足？\n    *   **运营层面**：是否存在库存不足、页面展示不佳等问题？\n3.  **探索交叉销售机会**：分析购买“智能设备”或“运动户外”的用户，是否同时购买了“数码配件”或“食品饮品”？可以尝试设计“买大件送小件”或“关联推荐”等策略，利用头部品类带动弱势品类的销售。', '已推荐图表', '2026-07-22 16:51:04', '2026-07-22 17:24:55');
INSERT INTO `analysis_query` VALUES (20, NULL, 1, 1, 1, 'Agent执行', '电商平台的整体销售趋势如何？销售额和订单数随时间如何变化？', 'trend_analysis', '用户询问销售趋势及销售额、订单数随时间的变化，属于时间序列趋势分析', '是', '是', 'SELECT DATE_FORMAT(o.pay_time, \'%Y-%m-%d\') AS day, SUM(o.pay_amount) AS sales_amount, COUNT(DISTINCT o.order_no) AS order_count FROM biz_order o GROUP BY DATE_FORMAT(o.pay_time, \'%Y-%m-%d\') ORDER BY day', '用户问题关注整体销售趋势，需要按时间维度（天）统计销售额和订单数。销售额对应pay_amount求和，订单数对应order_no去重计数，数据来源于biz_order表。', '[\"biz_order\"]', '[\"pay_time\",\"pay_amount\",\"order_no\"]', 'SELECT DATE_FORMAT(o.pay_time, \'%Y-%m-%d\') AS day, SUM(o.pay_amount) AS sales_amount, COUNT(DISTINCT o.order_no) AS order_count FROM biz_order o GROUP BY DATE_FORMAT(o.pay_time, \'%Y-%m-%d\') ORDER BY day limit 100', '通过', 'SQL安全校验通过', '[\"day\",\"sales_amount\",\"order_count\"]', '[{\"day\":\"2026-06-01\",\"sales_amount\":369,\"order_count\":1},{\"day\":\"2026-06-02\",\"sales_amount\":128,\"order_count\":1},{\"day\":\"2026-06-03\",\"sales_amount\":899,\"order_count\":1},{\"day\":\"2026-06-04\",\"sales_amount\":259,\"order_count\":1},{\"day\":\"2026-06-05\",\"sales_amount\":539,\"order_count\":1},{\"day\":\"2026-06-06\",\"sales_amount\":76,\"order_count\":1},{\"day\":\"2026-06-07\",\"sales_amount\":680,\"order_count\":1},{\"day\":\"2026-06-08\",\"sales_amount\":312,\"order_count\":1},{\"day\":\"2026-06-09\",\"sales_amount\":1046,\"order_count\":1},{\"day\":\"2026-06-10\",\"sales_amount\":188,\"order_count\":1},{\"day\":\"2026-06-11\",\"sales_amount\":729,\"order_count\":1},{\"day\":\"2026-06-12\",\"sales_amount\":156,\"order_count\":1}]', 12, 4, '', NULL, NULL, '{\"rowCount\":12,\"fields\":[\"day\",\"sales_amount\",\"order_count\"],\"sampleRows\":[{\"day\":\"2026-06-01\",\"sales_amount\":369,\"order_count\":1},{\"day\":\"2026-06-02\",\"sales_amount\":128,\"order_count\":1},{\"day\":\"2026-06-03\",\"sales_amount\":899,\"order_count\":1},{\"day\":\"2026-06-04\",\"sales_amount\":259,\"order_count\":1},{\"day\":\"2026-06-05\",\"sales_amount\":539,\"order_count\":1},{\"day\":\"2026-06-06\",\"sales_amount\":76,\"order_count\":1},{\"day\":\"2026-06-07\",\"sales_amount\":680,\"order_count\":1},{\"day\":\"2026-06-08\",\"sales_amount\":312,\"order_count\":1},{\"day\":\"2026-06-09\",\"sales_amount\":1046,\"order_count\":1},{\"day\":\"2026-06-10\",\"sales_amount\":188,\"order_count\":1}],\"numericStats\":{\"sales_amount\":{\"sum\":5381,\"avg\":448.4166666666667,\"min\":76,\"max\":1046},\"order_count\":{\"sum\":12,\"avg\":1,\"min\":1,\"max\":1}}}', 'line', '电商平台整体销售趋势', 'day', '[\"sales_amount\",\"order_count\"]', '{\"title\":{\"text\":\"电商平台整体销售趋势\"},\"tooltip\":{\"trigger\":\"axis\"},\"legend\":{},\"xAxis\":{\"type\":\"category\",\"data\":[\"2026-06-01\",\"2026-06-02\",\"2026-06-03\",\"2026-06-04\",\"2026-06-05\",\"2026-06-06\",\"2026-06-07\",\"2026-06-08\",\"2026-06-09\",\"2026-06-10\",\"2026-06-11\",\"2026-06-12\"]},\"yAxis\":{\"type\":\"value\"},\"series\":[{\"name\":\"sales_amount\",\"type\":\"line\",\"data\":[369,128,899,259,539,76,680,312,1046,188,729,156]},{\"name\":\"order_count\",\"type\":\"line\",\"data\":[1,1,1,1,1,1,1,1,1,1,1,1]}]}', '好的，这是根据您提供的查询结果生成的数据解读报告。\n\n---\n\n### **数据解读报告：电商平台销售趋势分析**\n\n**核心结论：**\n在2026年6月1日至6月10日期间，电商平台每日订单数稳定在1单，但销售额波动剧烈。这表明平台目前处于**低流量、高客单价波动**的运营状态，整体销售规模极小，尚未形成稳定的销售模式。\n\n**关键数据：**\n*   **总销售额：** 5,381元\n*   **总订单数：** 12单\n*   **日均销售额：** 约448.42元\n*   **日均订单数：** 1单\n*   **最高单日销售额：** 1,046元（6月9日）\n*   **最低单日销售额：** 76元（6月6日）\n\n**异常点分析：**\n1.  **订单数异常稳定：** 每日订单数均为1单，这是最显著的数据特征。这种极低且恒定的订单量不符合正常电商平台的销售规律，可能原因包括：数据采样问题、平台处于测试阶段、或仅有极少数忠实客户在持续下单。\n2.  **销售额剧烈波动：** 在订单数恒定的情况下，销售额从76元到1,046元不等，波动幅度高达13.7倍。这直接说明**客单价极不稳定**，销售完全依赖于单笔订单的金额大小，而非客户数量的增长。\n3.  **数据样本量过小：** 10天内仅12笔订单，任何单笔大额订单（如6月9日的1,046元）都会对整体趋势产生决定性影响，导致分析结论的可靠性较低。\n\n**业务建议：**\n1.  **首要任务：核实数据源与业务现状。** 请立即确认数据采集是否完整、准确。如果数据无误，需评估当前平台是否处于“内测”或“冷启动”阶段，并明确当前的核心业务目标（是测试功能、积累种子用户，还是正式运营）。\n2.  **聚焦用户增长，而非销售额波动。** 当前最核心的问题是“没有订单量”。建议立即启动拉新活动，例如：新用户专享优惠、分享有礼、社交媒体引流等，目标是先将日均订单数从1单提升至两位数。\n3.  **分析客单价构成，制定定价策略。** 针对销售额剧烈波动，需分析高客单价（如1,046元）和低客单价（如76元）订单的商品构成。如果高客单价商品是核心利润来源，可考虑推出“满减”或“组合套餐”来稳定并提升客单价；如果低客单价商品是引流品，则需加大推广力度。\n4.  **建立数据监控看板。** 建议增加对“访客数”、“转化率”、“新老客户占比”等核心流量指标的监控，以便更全面地诊断问题，而不仅仅是观察销售结果。', '[\"各商品类别的销售额和订单数分布如何？\", \"销售额和订单数是否存在明显的周期性或季节性波动？\", \"哪些商品或品类对整体销售额的贡献最大？\"]', '{\n  \"intent\": \"trend_analysis\",\n  \"reason\": \"用户询问销售趋势及销售额、订单数随时间的变化，属于时间序列趋势分析\",\n  \"needChart\": true,\n  \"needSql\": true\n}', '{\n  \"sql\": \"SELECT DATE_FORMAT(o.pay_time, \'%Y-%m-%d\') AS day, SUM(o.pay_amount) AS sales_amount, COUNT(DISTINCT o.order_no) AS order_count FROM biz_order o GROUP BY DATE_FORMAT(o.pay_time, \'%Y-%m-%d\') ORDER BY day\",\n  \"reason\": \"用户问题关注整体销售趋势，需要按时间维度（天）统计销售额和订单数。销售额对应pay_amount求和，订单数对应order_no去重计数，数据来源于biz_order表。\",\n  \"usedTables\": [\"biz_order\"],\n  \"usedFields\": [\"pay_time\", \"pay_amount\", \"order_no\"]\n}', NULL, '{\"chartType\": \"line\", \"xField\": \"day\", \"yFields\": [\"sales_amount\", \"order_count\"], \"title\": \"电商平台整体销售趋势\"}', '好的，这是根据您提供的查询结果生成的数据解读报告。\n\n---\n\n### **数据解读报告：电商平台销售趋势分析**\n\n**核心结论：**\n在2026年6月1日至6月10日期间，电商平台每日订单数稳定在1单，但销售额波动剧烈。这表明平台目前处于**低流量、高客单价波动**的运营状态，整体销售规模极小，尚未形成稳定的销售模式。\n\n**关键数据：**\n*   **总销售额：** 5,381元\n*   **总订单数：** 12单\n*   **日均销售额：** 约448.42元\n*   **日均订单数：** 1单\n*   **最高单日销售额：** 1,046元（6月9日）\n*   **最低单日销售额：** 76元（6月6日）\n\n**异常点分析：**\n1.  **订单数异常稳定：** 每日订单数均为1单，这是最显著的数据特征。这种极低且恒定的订单量不符合正常电商平台的销售规律，可能原因包括：数据采样问题、平台处于测试阶段、或仅有极少数忠实客户在持续下单。\n2.  **销售额剧烈波动：** 在订单数恒定的情况下，销售额从76元到1,046元不等，波动幅度高达13.7倍。这直接说明**客单价极不稳定**，销售完全依赖于单笔订单的金额大小，而非客户数量的增长。\n3.  **数据样本量过小：** 10天内仅12笔订单，任何单笔大额订单（如6月9日的1,046元）都会对整体趋势产生决定性影响，导致分析结论的可靠性较低。\n\n**业务建议：**\n1.  **首要任务：核实数据源与业务现状。** 请立即确认数据采集是否完整、准确。如果数据无误，需评估当前平台是否处于“内测”或“冷启动”阶段，并明确当前的核心业务目标（是测试功能、积累种子用户，还是正式运营）。\n2.  **聚焦用户增长，而非销售额波动。** 当前最核心的问题是“没有订单量”。建议立即启动拉新活动，例如：新用户专享优惠、分享有礼、社交媒体引流等，目标是先将日均订单数从1单提升至两位数。\n3.  **分析客单价构成，制定定价策略。** 针对销售额剧烈波动，需分析高客单价（如1,046元）和低客单价（如76元）订单的商品构成。如果高客单价商品是核心利润来源，可考虑推出“满减”或“组合套餐”来稳定并提升客单价；如果低客单价商品是引流品，则需加大推广力度。\n4.  **建立数据监控看板。** 建议增加对“访客数”、“转化率”、“新老客户占比”等核心流量指标的监控，以便更全面地诊断问题，而不仅仅是观察销售结果。', '已解读', '2026-07-22 16:57:54', '2026-07-22 16:58:04');
INSERT INTO `analysis_query` VALUES (21, NULL, 1, 1, 1, 'Agent执行', '哪些商品分类的销售额和订单数表现最好？', 'top_n_analysis', '用户询问哪些商品分类在销售额和订单数上表现最好，属于对多个指标进行排序并找出前几名的问题。', '是', '是', 'SELECT oi.category_name, SUM(o.pay_amount) AS sales_amount, COUNT(DISTINCT o.order_no) AS order_count FROM biz_order o JOIN biz_order_item oi ON o.order_no = oi.order_no GROUP BY oi.category_name ORDER BY sales_amount DESC, order_count DESC', '需要统计每个商品分类的销售额（pay_amount求和）和订单数（order_no去重计数），通过biz_order和biz_order_item关联，按category_name分组，并按销售额和订单数降序排列以找出表现最好的分类。', '[\"biz_order\",\"biz_order_item\"]', '[\"pay_amount\",\"order_no\",\"category_name\"]', 'SELECT oi.category_name, SUM(o.pay_amount) AS sales_amount, COUNT(DISTINCT o.order_no) AS order_count FROM biz_order o JOIN biz_order_item oi ON o.order_no = oi.order_no GROUP BY oi.category_name ORDER BY sales_amount DESC, order_count DESC limit 100', '通过', 'SQL安全校验通过', '[\"category_name\",\"sales_amount\",\"order_count\"]', '[{\"category_name\":\"智能设备\",\"sales_amount\":2484,\"order_count\":3},{\"category_name\":\"运动户外\",\"sales_amount\":1770,\"order_count\":2},{\"category_name\":\"数码配件\",\"sales_amount\":1418,\"order_count\":2},{\"category_name\":\"食品饮品\",\"sales_amount\":447,\"order_count\":2},{\"category_name\":\"美妆个护\",\"sales_amount\":360,\"order_count\":3}]', 5, 2, '', NULL, NULL, '{\"rowCount\":5,\"fields\":[\"category_name\",\"sales_amount\",\"order_count\"],\"sampleRows\":[{\"category_name\":\"智能设备\",\"sales_amount\":2484,\"order_count\":3},{\"category_name\":\"运动户外\",\"sales_amount\":1770,\"order_count\":2},{\"category_name\":\"数码配件\",\"sales_amount\":1418,\"order_count\":2},{\"category_name\":\"食品饮品\",\"sales_amount\":447,\"order_count\":2},{\"category_name\":\"美妆个护\",\"sales_amount\":360,\"order_count\":3}],\"numericStats\":{\"sales_amount\":{\"sum\":6479,\"avg\":1295.8,\"min\":360,\"max\":2484},\"order_count\":{\"sum\":12,\"avg\":2.4,\"min\":2,\"max\":3}}}', 'bar', '各商品分类销售额与订单数表现', 'category_name', '[\"sales_amount\",\"order_count\"]', '{\"title\":{\"text\":\"各商品分类销售额与订单数表现\"},\"tooltip\":{\"trigger\":\"axis\"},\"legend\":{},\"xAxis\":{\"type\":\"category\",\"data\":[\"智能设备\",\"运动户外\",\"数码配件\",\"食品饮品\",\"美妆个护\"]},\"yAxis\":{\"type\":\"value\"},\"series\":[{\"name\":\"sales_amount\",\"type\":\"bar\",\"data\":[2484,1770,1418,447,360]},{\"name\":\"order_count\",\"type\":\"bar\",\"data\":[3,2,2,2,3]}]}', '好的，根据您提供的查询结果，以下是为您生成的数据解读报告。\n\n---\n\n### **数据解读报告：商品分类销售表现分析**\n\n**核心结论：**\n在本次分析的商品分类中，**“智能设备”** 在销售额和订单数上均表现最为突出，是绝对的明星品类。**“运动户外”** 和 **“数码配件”** 紧随其后，销售额表现良好，但订单数略逊于智能设备。**“美妆个护”** 虽然订单数与智能设备持平，但销售额最低，显示出其客单价较低的特征。\n\n**关键数据：**\n1.  **销售额冠军：** **“智能设备”** 以 **2,484元** 的销售额位居榜首，远超其他品类，占总销售额的 **38.3%** (2484/6479)。\n2.  **订单数冠军：** **“智能设备”** 与 **“美妆个护”** 并列第一，均产生了 **3笔** 订单。但智能设备的销售额是美妆个护的 **6.9倍**，显示出其极高的客单价。\n3.  **销售额第二梯队：** **“运动户外”** (1,770元) 和 **“数码配件”** (1,418元) 销售额均超过千元，是重要的收入来源。\n4.  **平均表现：** 所有品类的平均销售额为 **1,295.8元**，平均订单数为 **2.4笔**。智能设备、运动户外和数码配件均高于平均销售额。\n\n**异常点分析：**\n1.  **“美妆个护”的“高订单低销售额”现象：** 该品类订单数最高（3笔），但销售额却最低（360元）。这表明其商品单价极低（平均每单仅120元），可能存在大量低价促销或小样销售的情况，虽然能带来流量和订单量，但对整体销售额贡献有限。\n2.  **“食品饮品”的订单效率偏低：** 该品类有2笔订单，但销售额仅为447元，平均每单223.5元。与“数码配件”（平均每单709元）和“运动户外”（平均每单885元）相比，其单笔订单价值明显偏低，可能存在打包销售或高单价商品销售不足的问题。\n\n**业务建议：**\n1.  **聚焦核心品类，加大投入：** 将更多营销资源、库存和推广预算倾斜至 **“智能设备”** 品类，该品类是当前最核心的增长引擎。可尝试通过捆绑销售、会员专享价等方式进一步提升其订单量。\n2.  **优化“美妆个护”的销售策略：** 针对其“高订单低销售额”的特点，建议：\n    *   **提升客单价：** 推出“满减”、“加价购”或“组合套装”活动，引导用户购买更高价值或更多数量的商品。\n    *   **调整选品：** 引入或主推中高端、高客单价的美妆个护产品，改善品类利润结构。\n3.  **挖掘“运动户外”与“数码配件”潜力：** 这两个品类销售额表现良好，但订单数仍有提升空间。建议通过内容营销（如运动教程、数码产品测评）、限时折扣或关联推荐（如购买智能设备推荐配件）来刺激更多购买。\n4.  **审视“食品饮品”的定价与组合：** 分析其订单构成，若多为低价商品，可考虑引入高价值商品（如进口食品、礼盒装）或优化现有商品的定价策略，以提高单笔订单价值。', '[\"这些商品分类的销售额和订单数随时间的变化趋势如何？\", \"表现最好的智能设备分类中，哪些具体商品贡献了主要销售额？\", \"不同商品分类的平均客单价是多少，与整体平均客单价相比如何？\"]', '{\n  \"intent\": \"top_n_analysis\",\n  \"reason\": \"用户询问哪些商品分类在销售额和订单数上表现最好，属于对多个指标进行排序并找出前几名的问题。\",\n  \"needChart\": true,\n  \"needSql\": true\n}', '{\n  \"sql\": \"SELECT oi.category_name, SUM(o.pay_amount) AS sales_amount, COUNT(DISTINCT o.order_no) AS order_count FROM biz_order o JOIN biz_order_item oi ON o.order_no = oi.order_no GROUP BY oi.category_name ORDER BY sales_amount DESC, order_count DESC\",\n  \"reason\": \"需要统计每个商品分类的销售额（pay_amount求和）和订单数（order_no去重计数），通过biz_order和biz_order_item关联，按category_name分组，并按销售额和订单数降序排列以找出表现最好的分类。\",\n  \"usedTables\": [\"biz_order\", \"biz_order_item\"],\n  \"usedFields\": [\"pay_amount\", \"order_no\", \"category_name\"]\n}', NULL, '{\n  \"chartType\": \"bar\",\n  \"xField\": \"category_name\",\n  \"yFields\": [\"sales_amount\", \"order_count\"],\n  \"title\": \"各商品分类销售额与订单数表现\"\n}', '好的，根据您提供的查询结果，以下是为您生成的数据解读报告。\n\n---\n\n### **数据解读报告：商品分类销售表现分析**\n\n**核心结论：**\n在本次分析的商品分类中，**“智能设备”** 在销售额和订单数上均表现最为突出，是绝对的明星品类。**“运动户外”** 和 **“数码配件”** 紧随其后，销售额表现良好，但订单数略逊于智能设备。**“美妆个护”** 虽然订单数与智能设备持平，但销售额最低，显示出其客单价较低的特征。\n\n**关键数据：**\n1.  **销售额冠军：** **“智能设备”** 以 **2,484元** 的销售额位居榜首，远超其他品类，占总销售额的 **38.3%** (2484/6479)。\n2.  **订单数冠军：** **“智能设备”** 与 **“美妆个护”** 并列第一，均产生了 **3笔** 订单。但智能设备的销售额是美妆个护的 **6.9倍**，显示出其极高的客单价。\n3.  **销售额第二梯队：** **“运动户外”** (1,770元) 和 **“数码配件”** (1,418元) 销售额均超过千元，是重要的收入来源。\n4.  **平均表现：** 所有品类的平均销售额为 **1,295.8元**，平均订单数为 **2.4笔**。智能设备、运动户外和数码配件均高于平均销售额。\n\n**异常点分析：**\n1.  **“美妆个护”的“高订单低销售额”现象：** 该品类订单数最高（3笔），但销售额却最低（360元）。这表明其商品单价极低（平均每单仅120元），可能存在大量低价促销或小样销售的情况，虽然能带来流量和订单量，但对整体销售额贡献有限。\n2.  **“食品饮品”的订单效率偏低：** 该品类有2笔订单，但销售额仅为447元，平均每单223.5元。与“数码配件”（平均每单709元）和“运动户外”（平均每单885元）相比，其单笔订单价值明显偏低，可能存在打包销售或高单价商品销售不足的问题。\n\n**业务建议：**\n1.  **聚焦核心品类，加大投入：** 将更多营销资源、库存和推广预算倾斜至 **“智能设备”** 品类，该品类是当前最核心的增长引擎。可尝试通过捆绑销售、会员专享价等方式进一步提升其订单量。\n2.  **优化“美妆个护”的销售策略：** 针对其“高订单低销售额”的特点，建议：\n    *   **提升客单价：** 推出“满减”、“加价购”或“组合套装”活动，引导用户购买更高价值或更多数量的商品。\n    *   **调整选品：** 引入或主推中高端、高客单价的美妆个护产品，改善品类利润结构。\n3.  **挖掘“运动户外”与“数码配件”潜力：** 这两个品类销售额表现良好，但订单数仍有提升空间。建议通过内容营销（如运动教程、数码产品测评）、限时折扣或关联推荐（如购买智能设备推荐配件）来刺激更多购买。\n4.  **审视“食品饮品”的定价与组合：** 分析其订单构成，若多为低价商品，可考虑引入高价值商品（如进口食品、礼盒装）或优化现有商品的定价策略，以提高单笔订单价值。', '已解读', '2026-07-22 16:58:05', '2026-07-22 16:58:15');
INSERT INTO `analysis_query` VALUES (22, NULL, 1, 1, 1, 'Agent执行', '不同城市的销售贡献如何？哪些城市是主要市场？', '地域分析', '用户询问不同城市的销售贡献和主要市场，涉及地域维度的销售数据分布与重点市场识别。', '是', '是', 'SELECT o.city, SUM(o.pay_amount) AS sales_amount, COUNT(DISTINCT o.order_no) AS order_count, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o GROUP BY o.city ORDER BY sales_amount DESC', '用户问题要求分析不同城市的销售贡献并识别主要市场。销售贡献通过销售额（pay_amount求和）衡量，同时可补充订单数和客单价。需要从biz_order表获取city和pay_amount字段，按城市分组并排序。', '[\"biz_order\"]', '[\"city\",\"pay_amount\",\"order_no\"]', 'SELECT o.city, SUM(o.pay_amount) AS sales_amount, COUNT(DISTINCT o.order_no) AS order_count, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o GROUP BY o.city ORDER BY sales_amount DESC limit 100', '通过', 'SQL安全校验通过', '[\"city\",\"sales_amount\",\"order_count\",\"avg_order_amount\"]', '[{\"city\":\"广州\",\"sales_amount\":1945,\"order_count\":2,\"avg_order_amount\":972.5},{\"city\":\"深圳\",\"sales_amount\":1268,\"order_count\":2,\"avg_order_amount\":634},{\"city\":\"杭州\",\"sales_amount\":1049,\"order_count\":2,\"avg_order_amount\":524.5},{\"city\":\"北京\",\"sales_amount\":447,\"order_count\":2,\"avg_order_amount\":223.5},{\"city\":\"上海\",\"sales_amount\":440,\"order_count\":2,\"avg_order_amount\":220},{\"city\":\"成都\",\"sales_amount\":232,\"order_count\":2,\"avg_order_amount\":116}]', 6, 3, '', NULL, NULL, '{\"rowCount\":6,\"fields\":[\"city\",\"sales_amount\",\"order_count\",\"avg_order_amount\"],\"sampleRows\":[{\"city\":\"广州\",\"sales_amount\":1945,\"order_count\":2,\"avg_order_amount\":972.5},{\"city\":\"深圳\",\"sales_amount\":1268,\"order_count\":2,\"avg_order_amount\":634},{\"city\":\"杭州\",\"sales_amount\":1049,\"order_count\":2,\"avg_order_amount\":524.5},{\"city\":\"北京\",\"sales_amount\":447,\"order_count\":2,\"avg_order_amount\":223.5},{\"city\":\"上海\",\"sales_amount\":440,\"order_count\":2,\"avg_order_amount\":220},{\"city\":\"成都\",\"sales_amount\":232,\"order_count\":2,\"avg_order_amount\":116}],\"numericStats\":{\"sales_amount\":{\"sum\":5381,\"avg\":896.8333333333334,\"min\":232,\"max\":1945},\"order_count\":{\"sum\":12,\"avg\":2,\"min\":2,\"max\":2},\"avg_order_amount\":{\"sum\":2690.5,\"avg\":448.4166666666667,\"min\":116,\"max\":972.5}}}', 'bar', '不同城市销售贡献分析', 'city', '[\"sales_amount\"]', '{\"title\":{\"text\":\"不同城市销售贡献分析\"},\"tooltip\":{\"trigger\":\"axis\"},\"legend\":{},\"xAxis\":{\"type\":\"category\",\"data\":[\"广州\",\"深圳\",\"杭州\",\"北京\",\"上海\",\"成都\"]},\"yAxis\":{\"type\":\"value\"},\"series\":[{\"name\":\"sales_amount\",\"type\":\"bar\",\"data\":[1945,1268,1049,447,440,232]}]}', '好的，这是根据您提供的查询结果生成的数据解读。\n\n---\n\n### **数据解读：不同城市销售贡献分析**\n\n#### **核心结论**\n1.  **销售高度集中**：**广州、深圳、杭州**三座城市贡献了总销售额的**79%**，是当前的核心市场。\n2.  **客单价差异显著**：各城市客单价差异巨大，广州的客单价（972.5元）是成都（116元）的**8.4倍**，表明不同城市的消费能力和产品偏好存在明显分层。\n3.  **订单量均等**：所有城市的订单数量均为2单，说明当前销售表现主要由**客单价驱动**，而非订单数量。\n\n#### **关键数据**\n*   **总销售额**：5,381元（6个城市，12笔订单）\n*   **主要市场（Top 3）**：\n    *   **广州**：销售额1,945元（占比36.1%），客单价972.5元（最高）\n    *   **深圳**：销售额1,268元（占比23.6%），客单价634元\n    *   **杭州**：销售额1,049元（占比19.5%），客单价524.5元\n*   **次要市场**：\n    *   **北京**：销售额447元（占比8.3%），客单价223.5元\n    *   **上海**：销售额440元（占比8.2%），客单价220元\n    *   **成都**：销售额232元（占比4.3%），客单价116元（最低）\n\n#### **异常点**\n*   **订单数量异常均等**：所有城市订单数均为2单，这在实际业务中极不寻常。可能原因包括：数据采样偏差、统计周期极短、或数据源仅展示了部分样本。**建议核实数据源**，确认是否遗漏了订单量更大的城市或时间段。\n*   **客单价断层**：广州的客单价（972.5元）远高于其他城市，几乎是第二名深圳（634元）的1.5倍。需排查广州是否存在高价值订单（如大客户采购）或特殊促销活动，导致数据异常偏高。\n\n#### **业务建议**\n1.  **聚焦核心市场，深挖增长潜力**：\n    *   **广州、深圳、杭州**是当前销售主力。建议针对这三个城市制定精细化运营策略，例如：分析高客单价订单的商品构成，推出针对性的高端产品或组合套餐；增加本地化营销活动，提升复购率。\n2.  **评估并激活潜力市场**：\n    *   **北京、上海**销售额相近，但客单价偏低。建议分析这两个城市的用户画像和消费偏好，尝试推出更符合当地需求的中低价位产品或引流活动，以提升订单量。\n    *   **成都**销售额最低，客单价也最低。建议先进行市场调研，判断是产品匹配度问题、品牌认知度不足，还是竞争激烈。若短期内无法提升，可考虑暂缓资源投入。\n3.  **优化数据采集与监控**：\n    *   针对“订单数均等”的异常，立即检查数据采集逻辑，确保能获取到完整的、包含不同订单量的城市数据。\n    *   建立按城市、按时间维度的销售监控看板，重点关注**订单量**和**客单价**两个核心指标的变化趋势，以便及时发现异常并调整策略。', '[\"不同城市的销售贡献随时间如何变化？比如广州的销售额是否一直领先？\", \"各城市的平均订单金额差异较大，是什么因素导致了这种差异？比如是产品类型还是客户群体不同？\", \"除了销售额，各城市的订单数量相同，但销售额差异显著，是否与客单价或促销活动有关？\"]', '{\n  \"intent\": \"地域分析\",\n  \"reason\": \"用户询问不同城市的销售贡献和主要市场，涉及地域维度的销售数据分布与重点市场识别。\",\n  \"needChart\": true,\n  \"needSql\": true\n}', '{\n  \"sql\": \"SELECT o.city, SUM(o.pay_amount) AS sales_amount, COUNT(DISTINCT o.order_no) AS order_count, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o GROUP BY o.city ORDER BY sales_amount DESC\",\n  \"reason\": \"用户问题要求分析不同城市的销售贡献并识别主要市场。销售贡献通过销售额（pay_amount求和）衡量，同时可补充订单数和客单价。需要从biz_order表获取city和pay_amount字段，按城市分组并排序。\",\n  \"usedTables\": [\"biz_order\"],\n  \"usedFields\": [\"city\", \"pay_amount\", \"order_no\"]\n}', NULL, '{\n  \"chartType\": \"bar\",\n  \"xField\": \"city\",\n  \"yFields\": [\"sales_amount\"],\n  \"title\": \"不同城市销售贡献分析\"\n}', '好的，这是根据您提供的查询结果生成的数据解读。\n\n---\n\n### **数据解读：不同城市销售贡献分析**\n\n#### **核心结论**\n1.  **销售高度集中**：**广州、深圳、杭州**三座城市贡献了总销售额的**79%**，是当前的核心市场。\n2.  **客单价差异显著**：各城市客单价差异巨大，广州的客单价（972.5元）是成都（116元）的**8.4倍**，表明不同城市的消费能力和产品偏好存在明显分层。\n3.  **订单量均等**：所有城市的订单数量均为2单，说明当前销售表现主要由**客单价驱动**，而非订单数量。\n\n#### **关键数据**\n*   **总销售额**：5,381元（6个城市，12笔订单）\n*   **主要市场（Top 3）**：\n    *   **广州**：销售额1,945元（占比36.1%），客单价972.5元（最高）\n    *   **深圳**：销售额1,268元（占比23.6%），客单价634元\n    *   **杭州**：销售额1,049元（占比19.5%），客单价524.5元\n*   **次要市场**：\n    *   **北京**：销售额447元（占比8.3%），客单价223.5元\n    *   **上海**：销售额440元（占比8.2%），客单价220元\n    *   **成都**：销售额232元（占比4.3%），客单价116元（最低）\n\n#### **异常点**\n*   **订单数量异常均等**：所有城市订单数均为2单，这在实际业务中极不寻常。可能原因包括：数据采样偏差、统计周期极短、或数据源仅展示了部分样本。**建议核实数据源**，确认是否遗漏了订单量更大的城市或时间段。\n*   **客单价断层**：广州的客单价（972.5元）远高于其他城市，几乎是第二名深圳（634元）的1.5倍。需排查广州是否存在高价值订单（如大客户采购）或特殊促销活动，导致数据异常偏高。\n\n#### **业务建议**\n1.  **聚焦核心市场，深挖增长潜力**：\n    *   **广州、深圳、杭州**是当前销售主力。建议针对这三个城市制定精细化运营策略，例如：分析高客单价订单的商品构成，推出针对性的高端产品或组合套餐；增加本地化营销活动，提升复购率。\n2.  **评估并激活潜力市场**：\n    *   **北京、上海**销售额相近，但客单价偏低。建议分析这两个城市的用户画像和消费偏好，尝试推出更符合当地需求的中低价位产品或引流活动，以提升订单量。\n    *   **成都**销售额最低，客单价也最低。建议先进行市场调研，判断是产品匹配度问题、品牌认知度不足，还是竞争激烈。若短期内无法提升，可考虑暂缓资源投入。\n3.  **优化数据采集与监控**：\n    *   针对“订单数均等”的异常，立即检查数据采集逻辑，确保能获取到完整的、包含不同订单量的城市数据。\n    *   建立按城市、按时间维度的销售监控看板，重点关注**订单量**和**客单价**两个核心指标的变化趋势，以便及时发现异常并调整策略。', '已解读', '2026-07-22 16:58:16', '2026-07-22 16:58:27');
INSERT INTO `analysis_query` VALUES (23, NULL, 1, 1, 1, 'Agent执行', '不同用户等级和来源渠道的销售表现有何差异？', '对比分析', '用户问题要求比较不同用户等级和来源渠道的销售表现差异，属于多维度对比分析。', '是', '是', 'SELECT u.user_level, u.source_channel, SUM(o.pay_amount) AS sales_amount, COUNT(DISTINCT o.order_no) AS order_count, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o JOIN biz_user u ON o.user_id = u.user_id GROUP BY u.user_level, u.source_channel ORDER BY u.user_level, u.source_channel', '用户问题要求分析不同用户等级和来源渠道的销售表现差异，涉及销售额、订单数和客单价指标。需要关联biz_order和biz_user表，按user_level和source_channel分组聚合。', '[\"biz_order\",\"biz_user\"]', '[\"pay_amount\",\"order_no\",\"user_level\",\"source_channel\"]', 'SELECT u.user_level, u.source_channel, SUM(o.pay_amount) AS sales_amount, COUNT(DISTINCT o.order_no) AS order_count, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o JOIN biz_user u ON o.user_id = u.user_id GROUP BY u.user_level, u.source_channel ORDER BY u.user_level, u.source_channel limit 100', '通过', 'SQL安全校验通过', NULL, NULL, NULL, 91, 'StatementCallback; bad SQL grammar [SELECT u.user_level, u.source_channel, SUM(o.pay_amount) AS sales_amount, COUNT(DISTINCT o.order_no) AS order_count, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o JOIN biz_user u ON o.user_id = u.user_id GROUP BY u.user_level, u.source_channel ORDER BY u.user_level, u.source_channel limit 100]', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '{\n  \"intent\": \"对比分析\",\n  \"reason\": \"用户问题要求比较不同用户等级和来源渠道的销售表现差异，属于多维度对比分析。\",\n  \"needChart\": true,\n  \"needSql\": true\n}', '{\n  \"sql\": \"SELECT u.user_level, u.source_channel, SUM(o.pay_amount) AS sales_amount, COUNT(DISTINCT o.order_no) AS order_count, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o JOIN biz_user u ON o.user_id = u.user_id GROUP BY u.user_level, u.source_channel ORDER BY u.user_level, u.source_channel\",\n  \"reason\": \"用户问题要求分析不同用户等级和来源渠道的销售表现差异，涉及销售额、订单数和客单价指标。需要关联biz_order和biz_user表，按user_level和source_channel分组聚合。\",\n  \"usedTables\": [\"biz_order\", \"biz_user\"],\n  \"usedFields\": [\"pay_amount\", \"order_no\", \"user_level\", \"source_channel\"]\n}', NULL, NULL, NULL, '执行失败', '2026-07-22 16:58:28', '2026-07-22 16:58:30');
INSERT INTO `analysis_query` VALUES (24, NULL, 1, 1, 1, 'Agent执行', '整体客单价是多少？不同维度（城市、分类、用户等级）下的客单价有何差异？', 'aggregate_query', '用户询问整体客单价以及按城市、分类、用户等级等维度分组的客单价差异，属于聚合查询和分组对比分析。', '是', '是', 'SELECT \'整体\' AS dimension_type, \'整体\' AS dimension_value, SUM(pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o UNION ALL SELECT \'城市\' AS dimension_type, o.city AS dimension_value, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o GROUP BY o.city UNION ALL SELECT \'分类\' AS dimension_type, i.category_name AS dimension_value, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o JOIN biz_order_item i ON o.order_no = i.order_no GROUP BY i.category_name UNION ALL SELECT \'用户等级\' AS dimension_type, u.user_level AS dimension_value, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o JOIN biz_user u ON o.user_id = u.user_id GROUP BY u.user_level', '整体客单价通过聚合所有订单的支付金额总和除以去重订单数计算。不同维度下的客单价分别按城市、商品分类、用户等级分组，并关联相应表获取维度字段。使用UNION ALL合并结果，便于对比。', '[\"biz_order\",\"biz_order_item\",\"biz_user\"]', '[\"pay_amount\",\"order_no\",\"city\",\"category_name\",\"user_level\"]', 'SELECT \'整体\' AS dimension_type, \'整体\' AS dimension_value, SUM(pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o UNION ALL SELECT \'城市\' AS dimension_type, o.city AS dimension_value, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o GROUP BY o.city UNION ALL SELECT \'分类\' AS dimension_type, i.category_name AS dimension_value, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o JOIN biz_order_item i ON o.order_no = i.order_no GROUP BY i.category_name UNION ALL SELECT \'用户等级\' AS dimension_type, u.user_level AS dimension_value, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o JOIN biz_user u ON o.user_id = u.user_id GROUP BY u.user_level limit 100', '通过', 'SQL安全校验通过', NULL, NULL, NULL, 2, 'StatementCallback; bad SQL grammar [SELECT \'整体\' AS dimension_type, \'整体\' AS dimension_value, SUM(pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o UNION ALL SELECT \'城市\' AS dimension_type, o.city AS dimension_value, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o GROUP BY o.city UNION ALL SELECT \'分类\' AS dimension_type, i.category_name AS dimension_value, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o JOIN biz_order_item i ON o.order_no = i.order_no GROUP BY i.category_name UNION ALL SELECT \'用户等级\' AS dimension_type, u.user_level AS dimension_value, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o JOIN biz_user u ON o.user_id = u.user_id GROUP BY u.user_level limit 100]', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '{\n  \"intent\": \"aggregate_query\",\n  \"reason\": \"用户询问整体客单价以及按城市、分类、用户等级等维度分组的客单价差异，属于聚合查询和分组对比分析。\",\n  \"needChart\": true,\n  \"needSql\": true\n}', '{\n  \"sql\": \"SELECT \'整体\' AS dimension_type, \'整体\' AS dimension_value, SUM(pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o UNION ALL SELECT \'城市\' AS dimension_type, o.city AS dimension_value, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o GROUP BY o.city UNION ALL SELECT \'分类\' AS dimension_type, i.category_name AS dimension_value, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o JOIN biz_order_item i ON o.order_no = i.order_no GROUP BY i.category_name UNION ALL SELECT \'用户等级\' AS dimension_type, u.user_level AS dimension_value, SUM(o.pay_amount) / NULLIF(COUNT(DISTINCT o.order_no), 0) AS avg_order_amount FROM biz_order o JOIN biz_user u ON o.user_id = u.user_id GROUP BY u.user_level\",\n  \"reason\": \"整体客单价通过聚合所有订单的支付金额总和除以去重订单数计算。不同维度下的客单价分别按城市、商品分类、用户等级分组，并关联相应表获取维度字段。使用UNION ALL合并结果，便于对比。\",\n  \"usedTables\": [\"biz_order\", \"biz_order_item\", \"biz_user\"],\n  \"usedFields\": [\"pay_amount\", \"order_no\", \"city\", \"category_name\", \"user_level\"]\n}', NULL, NULL, NULL, '执行失败', '2026-07-22 16:58:30', '2026-07-22 16:58:33');

-- ----------------------------
-- Table structure for analysis_report
-- ----------------------------
DROP TABLE IF EXISTS `analysis_report`;
CREATE TABLE `analysis_report`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `conversation_id` int NULL DEFAULT NULL COMMENT '会话ID',
  `plan_id` int NULL DEFAULT NULL COMMENT '计划ID',
  `dataset_id` int NULL DEFAULT NULL COMMENT '数据集ID',
  `user_id` int NULL DEFAULT NULL COMMENT '用户ID',
  `model_config_id` int NULL DEFAULT NULL COMMENT '模型配置ID',
  `report_title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '报告标题',
  `report_content` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '报告内容',
  `analysis_goal` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '分析目标',
  `report_status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '报告状态',
  `raw_response` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT 'AI原始响应',
  `create_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建时间',
  `update_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_analysis_report_conversation_id`(`conversation_id` ASC) USING BTREE,
  INDEX `idx_analysis_report_plan_id`(`plan_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '分析报告表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of analysis_report
-- ----------------------------

-- ----------------------------
-- Table structure for biz_order
-- ----------------------------
DROP TABLE IF EXISTS `biz_order`;
CREATE TABLE `biz_order`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `order_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '订单编号',
  `user_id` int NULL DEFAULT NULL COMMENT '用户ID',
  `city` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '下单城市',
  `pay_amount` decimal(10, 2) NULL DEFAULT NULL COMMENT '支付金额',
  `pay_time` datetime NULL DEFAULT NULL COMMENT '支付时间',
  `order_status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '订单状态',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_biz_order_no`(`order_no` ASC) USING BTREE,
  INDEX `idx_biz_order_pay_time`(`pay_time` ASC) USING BTREE,
  INDEX `idx_biz_order_city`(`city` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 13 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '业务订单表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of biz_order
-- ----------------------------
INSERT INTO `biz_order` VALUES (1, 'O20260601001', 1, '杭州', 369.00, '2026-06-01 10:12:00', '已支付');
INSERT INTO `biz_order` VALUES (2, 'O20260602001', 2, '上海', 128.00, '2026-06-02 11:20:00', '已支付');
INSERT INTO `biz_order` VALUES (3, 'O20260603001', 3, '广州', 899.00, '2026-06-03 15:45:00', '已支付');
INSERT INTO `biz_order` VALUES (4, 'O20260604001', 4, '北京', 259.00, '2026-06-04 09:18:00', '已支付');
INSERT INTO `biz_order` VALUES (5, 'O20260605001', 5, '深圳', 539.00, '2026-06-05 19:30:00', '已支付');
INSERT INTO `biz_order` VALUES (6, 'O20260606001', 6, '成都', 76.00, '2026-06-06 14:08:00', '已支付');
INSERT INTO `biz_order` VALUES (7, 'O20260607001', 1, '杭州', 680.00, '2026-06-07 16:22:00', '已支付');
INSERT INTO `biz_order` VALUES (8, 'O20260608001', 2, '上海', 312.00, '2026-06-08 13:16:00', '已支付');
INSERT INTO `biz_order` VALUES (9, 'O20260609001', 3, '广州', 1046.00, '2026-06-09 20:05:00', '已支付');
INSERT INTO `biz_order` VALUES (10, 'O20260610001', 4, '北京', 188.00, '2026-06-10 12:40:00', '已支付');
INSERT INTO `biz_order` VALUES (11, 'O20260611001', 5, '深圳', 729.00, '2026-06-11 21:10:00', '已支付');
INSERT INTO `biz_order` VALUES (12, 'O20260612001', 6, '成都', 156.00, '2026-06-12 08:55:00', '已退款');

-- ----------------------------
-- Table structure for biz_order_item
-- ----------------------------
DROP TABLE IF EXISTS `biz_order_item`;
CREATE TABLE `biz_order_item`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `order_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '订单编号',
  `product_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '商品名称',
  `category_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '商品分类',
  `quantity` int NULL DEFAULT NULL COMMENT '购买数量',
  `item_amount` decimal(10, 2) NULL DEFAULT NULL COMMENT '明细金额',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_biz_order_item_order_no`(`order_no` ASC) USING BTREE,
  INDEX `idx_biz_order_item_category`(`category_name` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 15 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '订单明细表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of biz_order_item
-- ----------------------------
INSERT INTO `biz_order_item` VALUES (1, 'O20260601001', '无线键盘', '数码配件', 1, 169.00);
INSERT INTO `biz_order_item` VALUES (2, 'O20260601001', '蓝牙鼠标', '数码配件', 1, 200.00);
INSERT INTO `biz_order_item` VALUES (3, 'O20260602001', '防晒乳', '美妆个护', 2, 128.00);
INSERT INTO `biz_order_item` VALUES (4, 'O20260603001', '智能手表', '智能设备', 1, 899.00);
INSERT INTO `biz_order_item` VALUES (5, 'O20260604001', '咖啡礼盒', '食品饮品', 1, 259.00);
INSERT INTO `biz_order_item` VALUES (6, 'O20260605001', '降噪耳机', '智能设备', 1, 539.00);
INSERT INTO `biz_order_item` VALUES (7, 'O20260606001', '洗护套装', '美妆个护', 1, 76.00);
INSERT INTO `biz_order_item` VALUES (8, 'O20260607001', '机械键盘', '数码配件', 1, 680.00);
INSERT INTO `biz_order_item` VALUES (9, 'O20260608001', '运动水杯', '运动户外', 3, 312.00);
INSERT INTO `biz_order_item` VALUES (10, 'O20260609001', '智能音箱', '智能设备', 2, 1046.00);
INSERT INTO `biz_order_item` VALUES (11, 'O20260610001', '坚果礼盒', '食品饮品', 1, 188.00);
INSERT INTO `biz_order_item` VALUES (12, 'O20260611001', '户外背包', '运动户外', 1, 329.00);
INSERT INTO `biz_order_item` VALUES (13, 'O20260611001', '速干衣', '运动户外', 2, 400.00);
INSERT INTO `biz_order_item` VALUES (14, 'O20260612001', '护手霜', '美妆个护', 3, 156.00);

-- ----------------------------
-- Table structure for biz_user
-- ----------------------------
DROP TABLE IF EXISTS `biz_user`;
CREATE TABLE `biz_user`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '用户编号',
  `user_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '用户名称',
  `city` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '城市',
  `user_level` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '用户等级',
  `source_channel` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '来源渠道',
  `register_date` date NULL DEFAULT NULL COMMENT '注册日期',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_biz_user_city`(`city` ASC) USING BTREE,
  INDEX `idx_biz_user_channel`(`source_channel` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 7 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '业务用户表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of biz_user
-- ----------------------------
INSERT INTO `biz_user` VALUES (1, 'U1001', '林晓', '杭州', '黄金会员', '抖音投放', '2026-05-01');
INSERT INTO `biz_user` VALUES (2, 'U1002', '周辰', '上海', '普通会员', '小红书', '2026-05-06');
INSERT INTO `biz_user` VALUES (3, 'U1003', '许言', '广州', '铂金会员', '自然搜索', '2026-05-09');
INSERT INTO `biz_user` VALUES (4, 'U1004', '陈然', '北京', '普通会员', '朋友推荐', '2026-05-14');
INSERT INTO `biz_user` VALUES (5, 'U1005', '宋一', '深圳', '黄金会员', '抖音投放', '2026-05-18');
INSERT INTO `biz_user` VALUES (6, 'U1006', '赵晴', '成都', '普通会员', '自然搜索', '2026-05-22');

-- ----------------------------
-- Table structure for course_order
-- ----------------------------
DROP TABLE IF EXISTS `course_order`;
CREATE TABLE `course_order`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `order_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '订单编号',
  `course_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '课程名称',
  `course_category` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '课程分类',
  `student_source` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '学员来源',
  `pay_amount` decimal(10, 2) NULL DEFAULT NULL COMMENT '支付金额',
  `pay_time` datetime NULL DEFAULT NULL COMMENT '支付时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_course_order_pay_time`(`pay_time` ASC) USING BTREE,
  INDEX `idx_course_order_category`(`course_category` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 7 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '课程订单表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of course_order
-- ----------------------------
INSERT INTO `course_order` VALUES (1, 'C20260601001', 'Spring Boot 项目实战', '后端开发', 'B站', 299.00, '2026-06-01 10:00:00');
INSERT INTO `course_order` VALUES (2, 'C20260602001', 'Vue3 管理系统开发', '前端开发', '公众号', 269.00, '2026-06-02 13:00:00');
INSERT INTO `course_order` VALUES (3, 'C20260603001', 'AI 应用开发入门', 'AI开发', '小红书', 399.00, '2026-06-03 15:00:00');
INSERT INTO `course_order` VALUES (4, 'C20260604001', 'Spring AI 项目课', 'AI开发', 'B站', 499.00, '2026-06-04 20:00:00');
INSERT INTO `course_order` VALUES (5, 'C20260605001', 'MySQL 数据库设计', '数据库', '自然搜索', 199.00, '2026-06-05 09:00:00');
INSERT INTO `course_order` VALUES (6, 'C20260606001', '求职项目包装课', '求职辅导', '公众号', 159.00, '2026-06-06 19:00:00');

-- ----------------------------
-- Table structure for dataset
-- ----------------------------
DROP TABLE IF EXISTS `dataset`;
CREATE TABLE `dataset`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '数据集名称',
  `business_scene` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '业务场景',
  `table_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '主分析表名',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '说明',
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '状态',
  `sort` int NULL DEFAULT NULL COMMENT '排序',
  `create_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建时间',
  `update_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_dataset_name`(`name` ASC) USING BTREE,
  INDEX `idx_dataset_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '数据集表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of dataset
-- ----------------------------
INSERT INTO `dataset` VALUES (1, '电商销售分析数据集', '电商销售分析', 'biz_order', '用于分析订单金额、商品分类、城市分布、用户消费和销售趋势。', '启用', 1, '2026-06-25 10:00:00', '2026-06-25 10:00:00');
INSERT INTO `dataset` VALUES (2, '课程订单分析数据集', '在线教育经营分析', 'course_order', '用于分析课程销量、学员来源、付款金额、课程转化和复购表现。', '启用', 2, '2026-06-25 10:00:00', '2026-06-25 10:00:00');
INSERT INTO `dataset` VALUES (3, '招聘岗位分析数据集', '求职招聘市场分析', 'job_position', '用于分析岗位数量、薪资区间、技能要求、城市分布和岗位趋势。', '启用', 3, '2026-06-25 10:00:00', '2026-07-21 16:35:10');

-- ----------------------------
-- Table structure for dataset_field
-- ----------------------------
DROP TABLE IF EXISTS `dataset_field`;
CREATE TABLE `dataset_field`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `dataset_id` int NULL DEFAULT NULL COMMENT '数据集ID',
  `table_id` int NULL DEFAULT NULL COMMENT '数据表ID',
  `field_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '字段名',
  `field_comment` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '字段说明',
  `field_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '字段类型',
  `semantic_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '语义类型',
  `business_meaning` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '业务含义',
  `query_enabled` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '是否可查询',
  `aggregate_enabled` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '是否可聚合',
  `sort` int NULL DEFAULT NULL COMMENT '排序',
  `create_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建时间',
  `update_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_dataset_field_dataset_id`(`dataset_id` ASC) USING BTREE,
  INDEX `idx_dataset_field_table_id`(`table_id` ASC) USING BTREE,
  INDEX `idx_dataset_field_name`(`field_name` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 13 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '字段语义表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of dataset_field
-- ----------------------------
INSERT INTO `dataset_field` VALUES (1, 1, 1, 'order_no', '订单编号', 'varchar', '标识', '订单唯一编号，用于关联订单主表和订单明细表。', '是', '否', 1, '2026-06-25 10:20:00', '2026-06-25 10:20:00');
INSERT INTO `dataset_field` VALUES (2, 1, 1, 'pay_amount', '支付金额', 'decimal', '指标', '订单实际支付金额，用于统计销售额、客单价和金额排行。', '是', '是', 2, '2026-06-25 10:20:00', '2026-06-25 10:20:00');
INSERT INTO `dataset_field` VALUES (3, 1, 1, 'pay_time', '支付时间', 'datetime', '时间', '订单支付成功时间，用于按天、周、月统计趋势。', '是', '否', 3, '2026-06-25 10:20:00', '2026-06-25 10:20:00');
INSERT INTO `dataset_field` VALUES (4, 1, 1, 'city', '下单城市', 'varchar', '维度', '用户下单所在城市，用于分析地区销售表现。', '是', '否', 4, '2026-06-25 10:20:00', '2026-06-25 10:20:00');
INSERT INTO `dataset_field` VALUES (5, 1, 2, 'category_name', '商品分类', 'varchar', '维度', '商品所属分类，用于分析不同品类销量和销售额。', '是', '否', 1, '2026-06-25 10:20:00', '2026-06-25 10:20:00');
INSERT INTO `dataset_field` VALUES (6, 1, 2, 'quantity', '购买数量', 'int', '指标', '订单明细中的商品购买数量，用于统计销量。', '是', '是', 2, '2026-06-25 10:20:00', '2026-06-25 10:20:00');
INSERT INTO `dataset_field` VALUES (7, 1, 3, 'source_channel', '来源渠道', 'varchar', '维度', '用户来源渠道，用于分析各渠道贡献。', '是', '否', 1, '2026-06-25 10:20:00', '2026-06-25 10:20:00');
INSERT INTO `dataset_field` VALUES (8, 1, 3, 'user_level', '用户等级', 'varchar', '维度', '用户会员等级，用于对比不同等级用户消费能力。', '是', '否', 2, '2026-06-25 10:20:00', '2026-06-25 10:20:00');
INSERT INTO `dataset_field` VALUES (9, 2, 4, 'course_name', '课程名称', 'varchar', '维度', '用户购买的课程名称，用于分析课程销量和收入。', '是', '否', 1, '2026-06-25 10:20:00', '2026-06-25 10:20:00');
INSERT INTO `dataset_field` VALUES (10, 2, 4, 'pay_amount', '支付金额', 'decimal', '指标', '课程订单实际支付金额，用于统计课程收入。', '是', '是', 2, '2026-06-25 10:20:00', '2026-06-25 10:20:00');
INSERT INTO `dataset_field` VALUES (11, 3, 5, 'city', '岗位城市', 'varchar', '维度', '招聘岗位所在城市，用于分析岗位区域分布。', '是', '否', 1, '2026-06-25 10:20:00', '2026-06-25 10:20:00');
INSERT INTO `dataset_field` VALUES (12, 3, 5, 'salary_max', '最高薪资', 'decimal', '指标', '岗位薪资区间上限，用于分析薪资水平。', '是', '是', 2, '2026-06-25 10:20:00', '2026-06-25 10:20:00');

-- ----------------------------
-- Table structure for dataset_table
-- ----------------------------
DROP TABLE IF EXISTS `dataset_table`;
CREATE TABLE `dataset_table`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `dataset_id` int NULL DEFAULT NULL COMMENT '数据集ID',
  `table_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '表名',
  `table_comment` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '表说明',
  `relation_description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '关系说明',
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '状态',
  `sort` int NULL DEFAULT NULL COMMENT '排序',
  `create_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建时间',
  `update_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_dataset_table_dataset_id`(`dataset_id` ASC) USING BTREE,
  INDEX `idx_dataset_table_name`(`table_name` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '数据表结构表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of dataset_table
-- ----------------------------
INSERT INTO `dataset_table` VALUES (1, 1, 'biz_order', '订单主表', '通过 biz_order.order_no = biz_order_item.order_no 关联订单明细；通过 biz_order.user_id = biz_user.id 关联用户。', '启用', 1, '2026-06-25 10:10:00', '2026-06-25 10:10:00');
INSERT INTO `dataset_table` VALUES (2, 1, 'biz_order_item', '订单明细表', '通过 biz_order_item.order_no = biz_order.order_no 关联订单主表。', '启用', 2, '2026-06-25 10:10:00', '2026-06-25 10:10:00');
INSERT INTO `dataset_table` VALUES (3, 1, 'biz_user', '用户信息表', '通过 biz_user.id = biz_order.user_id 关联订单主表，用于分析用户城市、等级和来源渠道。', '启用', 3, '2026-06-25 10:10:00', '2026-06-25 10:10:00');
INSERT INTO `dataset_table` VALUES (4, 2, 'course_order', '课程订单表', '记录课程购买、付款金额、课程分类和学员来源。', '启用', 1, '2026-06-25 10:10:00', '2026-06-25 10:10:00');
INSERT INTO `dataset_table` VALUES (5, 3, 'job_position', '招聘岗位表', '记录岗位城市、薪资区间、技能要求和发布时间。', '启用', 1, '2026-06-25 10:10:00', '2026-07-21 16:35:17');

-- ----------------------------
-- Table structure for job_position
-- ----------------------------
DROP TABLE IF EXISTS `job_position`;
CREATE TABLE `job_position`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `job_title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '岗位名称',
  `city` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '岗位城市',
  `salary_min` decimal(10, 2) NULL DEFAULT NULL COMMENT '最低薪资',
  `salary_max` decimal(10, 2) NULL DEFAULT NULL COMMENT '最高薪资',
  `skill_tags` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '技能标签',
  `publish_date` date NULL DEFAULT NULL COMMENT '发布日期',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_job_position_city`(`city` ASC) USING BTREE,
  INDEX `idx_job_position_publish_date`(`publish_date` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 7 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '招聘岗位表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of job_position
-- ----------------------------
INSERT INTO `job_position` VALUES (1, 'Java 开发工程师', '杭州', 12.00, 20.00, 'Java,Spring Boot,MySQL', '2026-06-01');
INSERT INTO `job_position` VALUES (2, '前端开发工程师', '上海', 10.00, 18.00, 'Vue,TypeScript,Element Plus', '2026-06-02');
INSERT INTO `job_position` VALUES (3, 'AI 应用开发工程师', '北京', 16.00, 28.00, 'Spring AI,Agent,Text-to-SQL', '2026-06-03');
INSERT INTO `job_position` VALUES (4, '数据分析师', '深圳', 11.00, 19.00, 'SQL,BI,ECharts', '2026-06-04');
INSERT INTO `job_position` VALUES (5, '后端开发工程师', '成都', 9.00, 15.00, 'Java,Redis,MyBatis', '2026-06-05');
INSERT INTO `job_position` VALUES (6, '大模型应用工程师', '广州', 15.00, 26.00, 'LLM,RAG,Function Calling', '2026-06-06');

-- ----------------------------
-- Table structure for metric_definition
-- ----------------------------
DROP TABLE IF EXISTS `metric_definition`;
CREATE TABLE `metric_definition`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `dataset_id` int NULL DEFAULT NULL COMMENT '数据集ID',
  `metric_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '指标名称',
  `metric_code` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '指标编码',
  `metric_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '指标类型',
  `formula` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '口径公式',
  `business_meaning` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '业务含义',
  `sql_expression` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT 'SQL表达式',
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '状态',
  `sort` int NULL DEFAULT NULL COMMENT '排序',
  `create_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建时间',
  `update_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_metric_dataset_id`(`dataset_id` ASC) USING BTREE,
  INDEX `idx_metric_code`(`metric_code` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '指标口径表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of metric_definition
-- ----------------------------
INSERT INTO `metric_definition` VALUES (1, 1, '销售额', 'sales_amount', '基础指标', '支付金额求和', '统计订单实际支付金额总和，用于衡量整体销售规模。', 'sum(pay_amount)', '启用', 1, '2026-06-25 10:30:00', '2026-06-25 10:30:00');
INSERT INTO `metric_definition` VALUES (2, 1, '订单数', 'order_count', '基础指标', '订单编号去重计数', '统计有效订单数量，用于衡量交易规模。', 'count(distinct order_no)', '启用', 2, '2026-06-25 10:30:00', '2026-06-25 10:30:00');
INSERT INTO `metric_definition` VALUES (3, 1, '客单价', 'avg_order_amount', '计算指标', '销售额 / 订单数', '衡量每笔订单平均支付金额。', 'sum(pay_amount) / nullif(count(distinct order_no), 0)', '启用', 3, '2026-06-25 10:30:00', '2026-06-25 10:30:00');
INSERT INTO `metric_definition` VALUES (4, 2, '课程收入', 'course_income', '基础指标', '课程支付金额求和', '统计课程订单带来的实际收入。', 'sum(pay_amount)', '启用', 1, '2026-06-25 10:30:00', '2026-06-25 10:30:00');
INSERT INTO `metric_definition` VALUES (5, 3, '平均最高薪资', 'avg_salary_max', '计算指标', '最高薪资平均值', '衡量岗位薪资区间上限的平均水平。', 'avg(salary_max)', '启用', 1, '2026-06-25 10:30:00', '2026-07-21 16:47:25');

-- ----------------------------
-- Table structure for prompt_template
-- ----------------------------
DROP TABLE IF EXISTS `prompt_template`;
CREATE TABLE `prompt_template`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `template_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '模板名称',
  `template_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '模板类型',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '模板内容',
  `variables` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '变量',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '说明',
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '状态',
  `sort` int NULL DEFAULT NULL COMMENT '排序',
  `create_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '创建时间',
  `update_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_prompt_template_type`(`template_type` ASC) USING BTREE,
  INDEX `idx_prompt_template_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 7 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = 'Prompt模板表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of prompt_template
-- ----------------------------
INSERT INTO `prompt_template` VALUES (1, '默认意图识别模板', '意图识别', '你是数据分析意图识别助手。请根据用户问题识别分析类型，只返回结构化 JSON，包含 intent、reason、needChart、needSql 字段。用户问题：{userQuestion}', 'userQuestion', '用于识别趋势、排行、占比、对比、明细、异常等分析意图。', '启用', 1, '2026-06-25 11:10:00', '2026-06-25 11:10:00');
INSERT INTO `prompt_template` VALUES (2, '默认SQL生成模板', 'SQL生成', '你是 Text-to-SQL 助手。请根据数据集结构、字段语义、指标口径和用户问题生成只读 SQL，只返回 JSON，包含 sql、reason、usedTables、usedFields 字段。数据集结构：{datasetSchema}。指标口径：{metricDefinitions}。用户问题：{userQuestion}', 'datasetSchema,metricDefinitions,userQuestion', '用于根据业务元数据生成安全可校验的查询 SQL。', '启用', 2, '2026-06-25 11:10:00', '2026-06-25 11:10:00');
INSERT INTO `prompt_template` VALUES (3, '默认SQL纠错模板', 'SQL纠错', '你是 SQL 修正助手。请根据错误信息、原始 SQL 和数据集结构修正 SQL，只返回 JSON，包含 sql 和 fixReason 字段。原始 SQL：{originSql}。错误信息：{errorMessage}。数据集结构：{datasetSchema}', 'originSql,errorMessage,datasetSchema', '用于 SQL 执行失败后的自动修正。', '启用', 3, '2026-06-25 11:10:00', '2026-06-25 11:10:00');
INSERT INTO `prompt_template` VALUES (4, '默认图表推荐模板', '图表推荐', '你是 BI 图表推荐助手。请根据用户问题和查询结果字段推荐图表类型，只返回 JSON，包含 chartType、xField、yFields、title 字段。用户问题：{userQuestion}。结果字段：{resultFields}', 'userQuestion,resultFields', '用于推荐折线图、柱状图、饼图或表格。', '启用', 4, '2026-06-25 11:10:00', '2026-06-25 11:10:00');
INSERT INTO `prompt_template` VALUES (5, '默认数据解读模板', '数据解读', '你是业务数据分析师。请根据用户问题和查询结果生成数据解读，包含核心结论、关键数据、异常点和业务建议。用户问题：{userQuestion}。查询结果摘要：{resultSummary}', 'userQuestion,resultSummary', '用于根据查询结果生成业务解读。', '启用', 5, '2026-06-25 11:10:00', '2026-06-25 11:10:00');
INSERT INTO `prompt_template` VALUES (6, '默认报告生成模板', '报告生成', '你是数据分析报告助手。请根据多轮分析过程生成结构化报告，包含分析目标、查询过程、图表结论、关键洞察和行动建议。分析过程：{analysisSteps}', 'analysisSteps', '用于把多轮分析沉淀为完整报告。', '启用', 6, '2026-06-25 11:10:00', '2026-06-25 11:10:00');

-- ----------------------------
-- Table structure for user
-- ----------------------------
DROP TABLE IF EXISTS `user`;
CREATE TABLE `user`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `username` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '账号',
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '密码',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '姓名',
  `avatar` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '头像',
  `role` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '角色',
  `phone` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '电话',
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '邮箱',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of user
-- ----------------------------
INSERT INTO `user` VALUES (1, 'admin', 'admin', '管理员', 'http://localhost:9090/files/download/avatar.jpeg', 'ADMIN', '18899990011', 'admin@163.com');
INSERT INTO `user` VALUES (2, 'aaa', '123', '数据分析师', 'http://localhost:9090/files/download/1775913605328-8.png', 'USER', '18800009999', 'analyst@example.com');
INSERT INTO `user` VALUES (3, 'bbb', '123', '业务运营', 'http://localhost:9090/files/download/1775915092599-17.png', 'USER', '18877776666', 'operator@example.com');

SET FOREIGN_KEY_CHECKS = 1;
