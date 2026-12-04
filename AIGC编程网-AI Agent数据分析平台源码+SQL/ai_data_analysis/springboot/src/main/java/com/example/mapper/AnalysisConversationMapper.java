package com.example.mapper;

import com.example.entity.AnalysisConversation;
import org.apache.ibatis.annotations.Select;

import java.util.List;

public interface AnalysisConversationMapper {
    int insert(AnalysisConversation analysisConversation);
    void updateById(AnalysisConversation analysisConversation);
    void deleteById(Integer id);
    @Select("select * from analysis_conversation where id = #{id}")
    AnalysisConversation selectById(Integer id);
    List<AnalysisConversation> selectAll(AnalysisConversation analysisConversation);
}
