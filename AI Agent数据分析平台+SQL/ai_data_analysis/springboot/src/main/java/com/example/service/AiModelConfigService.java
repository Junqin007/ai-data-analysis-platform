package com.example.service;

import cn.hutool.core.date.DateUtil;
import cn.hutool.core.util.ObjectUtil;
import cn.hutool.core.util.StrUtil;
import com.example.common.enums.ResultCodeEnum;
import com.example.entity.AiModelConfig;
import com.example.exception.CustomException;
import com.example.mapper.AiModelConfigMapper;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class AiModelConfigService {

    @Resource
    private AiModelConfigMapper aiModelConfigMapper;
    @Resource
    private AccessControlService accessControlService;

    public void add(AiModelConfig aiModelConfig) {
        validateConfig(aiModelConfig);
        AiModelConfig dbConfig = aiModelConfigMapper.selectByConfigName(aiModelConfig.getConfigName());
        if (ObjectUtil.isNotNull(dbConfig)) {
            throw new CustomException("5010", "模型配置名称已存在");
        }
        fillDefault(aiModelConfig, true);
        aiModelConfigMapper.insert(aiModelConfig);
    }

    public void updateById(AiModelConfig aiModelConfig) {
        validateConfig(aiModelConfig);
        AiModelConfig dbConfig = aiModelConfigMapper.selectByConfigName(aiModelConfig.getConfigName());
        if (ObjectUtil.isNotNull(dbConfig) && !dbConfig.getId().equals(aiModelConfig.getId())) {
            throw new CustomException("5010", "模型配置名称已存在");
        }
        fillDefault(aiModelConfig, false);
        aiModelConfigMapper.updateById(aiModelConfig);
    }

    public void deleteById(Integer id) {
        aiModelConfigMapper.deleteById(id);
    }

    public void deleteBatch(List<Integer> ids) {
        for (Integer id : ids) {
            aiModelConfigMapper.deleteById(id);
        }
    }

    public List<AiModelConfig> selectAll(AiModelConfig aiModelConfig) {
        boolean admin = accessControlService.isAdmin();
        if (!admin) {
            aiModelConfig.setStatus("启用");
        }
        List<AiModelConfig> list = aiModelConfigMapper.selectAll(aiModelConfig);
        if (!admin) {
            list.forEach(item -> item.setApiKey(""));
        }
        return list;
    }

    public PageInfo<AiModelConfig> selectPage(AiModelConfig aiModelConfig, Integer pageNum, Integer pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        List<AiModelConfig> list = aiModelConfigMapper.selectAll(aiModelConfig);
        return PageInfo.of(list);
    }

    private void validateConfig(AiModelConfig aiModelConfig) {
        if (StrUtil.isBlank(aiModelConfig.getConfigName()) || StrUtil.isBlank(aiModelConfig.getProvider()) || StrUtil.isBlank(aiModelConfig.getModelName())) {
            throw new CustomException(ResultCodeEnum.PARAM_LOST_ERROR);
        }
    }

    private void fillDefault(AiModelConfig aiModelConfig, boolean create) {
        if (StrUtil.isBlank(aiModelConfig.getStatus())) {
            aiModelConfig.setStatus("启用");
        }
        if (StrUtil.isBlank(aiModelConfig.getModelPurpose())) {
            aiModelConfig.setModelPurpose("通用模型");
        }
        if (ObjectUtil.isNull(aiModelConfig.getTemperature())) {
            aiModelConfig.setTemperature(0.2);
        }
        if (ObjectUtil.isNull(aiModelConfig.getMaxTokens())) {
            aiModelConfig.setMaxTokens(2000);
        }
        if (ObjectUtil.isNull(aiModelConfig.getSort())) {
            aiModelConfig.setSort(1);
        }
        String now = DateUtil.now();
        if (create) {
            aiModelConfig.setCreateTime(now);
        }
        aiModelConfig.setUpdateTime(now);
    }
}
