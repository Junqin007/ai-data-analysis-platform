package com.example.service;

import cn.hutool.core.util.ObjectUtil;
import cn.hutool.core.util.StrUtil;
import com.example.entity.AiModelConfig;
import com.example.exception.CustomException;
import com.example.mapper.AiModelConfigMapper;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class AiModelSelectorService {

    public static final String PURPOSE_GENERAL = "通用模型";
    public static final String PURPOSE_TEXT = "文本分析";
    public static final String PURPOSE_SQL = "SQL分析";
    public static final String PURPOSE_REPORT = "报告生成";

    @Resource
    private AiModelConfigMapper aiModelConfigMapper;

    public AiModelConfig selectModel(Integer modelConfigId, String... preferredPurposes) {
        if (ObjectUtil.isNotNull(modelConfigId)) {
            AiModelConfig modelConfig = aiModelConfigMapper.selectById(modelConfigId);
            if (ObjectUtil.isNotNull(modelConfig) && "启用".equals(modelConfig.getStatus())) {
                return modelConfig;
            }
        }
        for (String purpose : preferredPurposes) {
            AiModelConfig modelConfig = selectEnabledByPurpose(purpose);
            if (ObjectUtil.isNotNull(modelConfig)) {
                return modelConfig;
            }
        }
        AiModelConfig generalModel = selectEnabledByPurpose(PURPOSE_GENERAL);
        if (ObjectUtil.isNotNull(generalModel)) {
            return generalModel;
        }
        AiModelConfig query = new AiModelConfig();
        query.setStatus("启用");
        List<AiModelConfig> list = aiModelConfigMapper.selectAll(query);
        if (list.isEmpty()) {
            throw new CustomException("5012", "请先启用AI模型配置");
        }
        return list.get(0);
    }

    private AiModelConfig selectEnabledByPurpose(String purpose) {
        if (StrUtil.isBlank(purpose)) {
            return null;
        }
        AiModelConfig query = new AiModelConfig();
        query.setStatus("启用");
        query.setModelPurpose(purpose);
        List<AiModelConfig> list = aiModelConfigMapper.selectAll(query);
        return list.isEmpty() ? null : list.get(0);
    }
}
