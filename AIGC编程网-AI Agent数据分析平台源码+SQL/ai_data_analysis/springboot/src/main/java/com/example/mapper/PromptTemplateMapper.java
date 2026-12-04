package com.example.mapper;

import com.example.entity.PromptTemplate;
import org.apache.ibatis.annotations.Param;

import java.util.List;

public interface PromptTemplateMapper {

    int insert(PromptTemplate promptTemplate);

    void updateById(PromptTemplate promptTemplate);

    void deleteById(Integer id);

    PromptTemplate selectByTypeAndName(@Param("templateType") String templateType, @Param("templateName") String templateName);

    List<PromptTemplate> selectAll(PromptTemplate promptTemplate);
}
