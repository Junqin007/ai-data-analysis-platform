package com.example.service;

import cn.hutool.core.date.DateUtil;
import cn.hutool.core.util.ObjectUtil;
import cn.hutool.core.util.StrUtil;
import com.example.common.enums.ResultCodeEnum;
import com.example.entity.PromptTemplate;
import com.example.exception.CustomException;
import com.example.mapper.PromptTemplateMapper;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class PromptTemplateService {

    @Resource
    private PromptTemplateMapper promptTemplateMapper;

    public void add(PromptTemplate promptTemplate) {
        validateTemplate(promptTemplate);
        PromptTemplate dbTemplate = promptTemplateMapper.selectByTypeAndName(promptTemplate.getTemplateType(), promptTemplate.getTemplateName());
        if (ObjectUtil.isNotNull(dbTemplate)) {
            throw new CustomException("5011", "同类型下模板名称已存在");
        }
        fillDefault(promptTemplate, true);
        promptTemplateMapper.insert(promptTemplate);
    }

    public void updateById(PromptTemplate promptTemplate) {
        validateTemplate(promptTemplate);
        PromptTemplate dbTemplate = promptTemplateMapper.selectByTypeAndName(promptTemplate.getTemplateType(), promptTemplate.getTemplateName());
        if (ObjectUtil.isNotNull(dbTemplate) && !dbTemplate.getId().equals(promptTemplate.getId())) {
            throw new CustomException("5011", "同类型下模板名称已存在");
        }
        fillDefault(promptTemplate, false);
        promptTemplateMapper.updateById(promptTemplate);
    }

    public void deleteById(Integer id) {
        promptTemplateMapper.deleteById(id);
    }

    public void deleteBatch(List<Integer> ids) {
        for (Integer id : ids) {
            promptTemplateMapper.deleteById(id);
        }
    }

    public PageInfo<PromptTemplate> selectPage(PromptTemplate promptTemplate, Integer pageNum, Integer pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        List<PromptTemplate> list = promptTemplateMapper.selectAll(promptTemplate);
        return PageInfo.of(list);
    }

    private void validateTemplate(PromptTemplate promptTemplate) {
        if (StrUtil.isBlank(promptTemplate.getTemplateName()) || StrUtil.isBlank(promptTemplate.getTemplateType()) || StrUtil.isBlank(promptTemplate.getContent())) {
            throw new CustomException(ResultCodeEnum.PARAM_LOST_ERROR);
        }
    }

    private void fillDefault(PromptTemplate promptTemplate, boolean create) {
        if (StrUtil.isBlank(promptTemplate.getStatus())) {
            promptTemplate.setStatus("启用");
        }
        if (ObjectUtil.isNull(promptTemplate.getSort())) {
            promptTemplate.setSort(1);
        }
        String now = DateUtil.now();
        if (create) {
            promptTemplate.setCreateTime(now);
        }
        promptTemplate.setUpdateTime(now);
    }
}
