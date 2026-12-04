package com.example.mapper;

import com.example.entity.AnalysisReport;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

public interface AnalysisReportMapper {
    int insert(AnalysisReport analysisReport);
    int updateById(AnalysisReport analysisReport);
    void deleteByPlanId(Integer planId);
    void deleteById(Integer id);
    void deleteOtherByPlanId(@Param("planId") Integer planId, @Param("id") Integer id);
    @Select("select * from analysis_report where id = #{id}")
    AnalysisReport selectById(Integer id);
    @Select("select * from analysis_report where plan_id = #{planId} order by id desc limit 1")
    AnalysisReport selectByPlanId(Integer planId);
    List<AnalysisReport> selectAll(AnalysisReport analysisReport);
}
