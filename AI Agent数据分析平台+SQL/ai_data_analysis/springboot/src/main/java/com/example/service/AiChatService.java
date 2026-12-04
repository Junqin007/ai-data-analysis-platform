package com.example.service;

import cn.hutool.core.util.StrUtil;
import com.example.entity.AiModelConfig;
import com.example.exception.CustomException;
import jakarta.annotation.Resource;
import org.springframework.ai.chat.model.ChatResponse;
import org.springframework.ai.chat.model.Generation;
import org.springframework.stereotype.Service;

@Service
public class AiChatService {

    /**
     * 所有 AI 能力的统一系统提示。
     * 平台里的意图识别、Text-to-SQL、图表推荐、数据解读、Agent 计划生成、报告生成都要求模型按结构化格式回复，
     * 这条系统消息作为共同前提，具体的输出格式由各业务 Prompt 在 user 消息里约定。
     */
    private static final String SYSTEM_PROMPT =
            "你是AI Agent数据分析平台中的专业数据分析助手，所有输出必须遵守用户要求的结构。";

    // 按 ai_model_config 表里的配置构建 Spring AI 的 ChatClient
    @Resource
    private SpringAiModelFactory springAiModelFactory;

    /**
     * 同步调用大模型，等模型把话说完再一次性返回。
     * 平台所有 AI 能力都经过这里发起请求：业务 Service 先通过 AiModelSelectorService 按用途选出模型配置，
     * 再把选中的 AiModelConfig 和拼好的 Prompt 交给这个方法。
     *
     * ChatClient 是 Spring AI 的对话入口：拼 OpenAI 兼容报文、带 Authorization 头、
     * 从响应里取 choices[0].message.content，这些都由它完成，这里只负责给出系统提示和业务 Prompt。
     */
    public String chat(AiModelConfig modelConfig, String prompt) {
        if (modelConfig == null || StrUtil.isBlank(modelConfig.getBaseUrl()) || StrUtil.isBlank(modelConfig.getApiKey())) {
            throw new CustomException("5012", "请先维护可用的AI模型配置");
        }
        try {
            ChatResponse response = springAiModelFactory.getChatClient(modelConfig)
                    .prompt()
                    // 统一系统提示作为共同前提
                    .system(SYSTEM_PROMPT)
                    // 业务 Prompt 作为一条 user 消息发给模型
                    .user(prompt)
                    // call() 是阻塞调用，等模型输出完整内容
                    .call()
                    .chatResponse();

            Generation generation = response == null ? null : response.getResult();
            if (generation == null || generation.getOutput() == null
                    || StrUtil.isBlank(generation.getOutput().getText())) {
                throw new CustomException("5013", "AI模型返回内容为空");
            }
            return generation.getOutput().getText();
        } catch (CustomException e) {
            throw e;
        } catch (Exception e) {
            throw new CustomException("5013", "AI模型调用异常：" + e.getMessage());
        }
    }
}
