package com.example.service;

import cn.hutool.core.util.StrUtil;
import com.example.entity.AiModelConfig;
import com.example.exception.CustomException;
import org.springframework.ai.chat.client.ChatClient;
import org.springframework.ai.openai.OpenAiChatModel;
import org.springframework.ai.openai.OpenAiChatOptions;
import org.springframework.stereotype.Component;

import java.time.Duration;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * 按数据库里的模型配置构建 Spring AI 的 ChatClient。
 *
 * Spring AI 的常规用法是把模型信息写在 application.yml 里，由自动配置生成一个 ChatModel Bean。
 * 但本项目的模型配置存在 ai_model_config 表里，管理员在后台【AI模型配置】改完就要立刻生效、不能重启，
 * 所以这里不用自动配置的 Bean，而是自己按配置构建，并把构建结果缓存起来复用。
 */
@Component
public class SpringAiModelFactory {

    /**
     * 表里没填温度时用的兜底值。意图识别、Text-to-SQL、图表推荐都要模型稳定返回 JSON，
     * 温度低一点输出更规整，所以兜底值取一个较低的温度。
     */
    private static final Double DEFAULT_TEMPERATURE = 0.2;

    /**
     * 一次模型调用从发出请求到读完响应的总时长上限。
     *
     * Spring AI 2.0 的 OpenAI 客户端底层是 OkHttp，这个时长对应 OkHttp 的整次调用超时，
     * 连接、发送和读取都算在里面，所以只需要这一个值。
     *
     * 平台里的 AI 调用都是同步的（意图识别、SQL 生成、图表推荐、数据解读、报告生成），
     * 每次调用都占着一条 Web 请求线程，没有超时的话模型不响应就会一直卡住页面。
     */
    private static final Duration TIMEOUT = Duration.ofSeconds(60);

    // 缓存已构建的 ChatClient，key 由配置内容拼成，配置变了 key 就变，自然拿到新实例
    private final Map<String, ChatClient> chatClientCache = new ConcurrentHashMap<>();

    /**
     * 取（或构建）一个 ChatClient，供 AiChatService 用 call() 发起同步问答。
     *
     * @param config 后台【AI模型配置】里选中的那条配置
     */
    public ChatClient getChatClient(AiModelConfig config) {
        validate(config);
        return chatClientCache.computeIfAbsent(cacheKey(config), key -> ChatClient.create(buildChatModel(config)));
    }

    private OpenAiChatModel buildChatModel(AiModelConfig config) {
        OpenAiChatOptions.Builder optionsBuilder = OpenAiChatOptions.builder()
                // 接口地址、密钥都来自 ai_model_config 表，不从 application.yml 读
                .baseUrl(normalizeBaseUrl(config.getBaseUrl()))
                .apiKey(config.getApiKey())
                // 模型名来自配置里的 model_name，例如 deepseek-chat
                .model(config.getModelName())
                // 温度取配置里的值，没填就用兜底值
                .temperature(config.getTemperature() == null ? DEFAULT_TEMPERATURE : config.getTemperature())
                .timeout(TIMEOUT);
        // max_tokens 只有配置里填了才带上，让服务商用自己的默认上限，避免把输出限得太短
        if (config.getMaxTokens() != null && config.getMaxTokens() > 0) {
            optionsBuilder.maxTokens(config.getMaxTokens());
        }
        return OpenAiChatModel.builder()
                .options(optionsBuilder.build())
                .build();
    }

    /**
     * 整理表里的 base_url。
     *
     * 表里的 base_url 允许管理员写三种形式：只写服务商根地址（https://api.deepseek.com）、
     * 写到版本号（https://api.deepseek.com/v1）、或者写完整的聊天补全地址。
     * OpenAI 客户端会在 baseUrl 后面自己拼上 /chat/completions，
     * 所以这里去掉末尾的斜杠，管理员写了完整地址时再把 /chat/completions 去掉，
     * 保证三种写法最终请求到的都是同一个地址。
     */
    private String normalizeBaseUrl(String baseUrl) {
        String url = StrUtil.removeSuffix(baseUrl.trim(), "/");
        return StrUtil.removeSuffix(url, "/chat/completions");
    }

    /**
     * 缓存 key 用配置内容拼，而不是用主键 ID。
     * 这样管理员改了 Key、模型名、温度或 max_tokens 之后 key 会变，下次调用自动构建新实例，不会命中旧配置。
     */
    private String cacheKey(AiModelConfig config) {
        return config.getBaseUrl() + "|" + config.getApiKey() + "|" + config.getModelName()
                + "|" + config.getTemperature() + "|" + config.getMaxTokens();
    }

    private void validate(AiModelConfig config) {
        if (config == null
                || StrUtil.hasBlank(config.getBaseUrl(), config.getApiKey(), config.getModelName())) {
            throw new CustomException("5012", "模型配置不完整，请先补充接口地址、API Key 和模型名称");
        }
    }
}
