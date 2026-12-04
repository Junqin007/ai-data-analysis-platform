package com.example.mapper;

import com.example.entity.AnalysisQuery;
import org.apache.ibatis.annotations.Select;

import java.util.List;

public interface AnalysisQueryMapper {

    int insert(AnalysisQuery analysisQuery);

    void updateById(AnalysisQuery analysisQuery);

    void deleteById(Integer id);

    @Select("select * from analysis_query where id = #{id}")
    AnalysisQuery selectById(Integer id);

    List<AnalysisQuery> selectAll(AnalysisQuery analysisQuery);
}
