package com.example.mapper;

import com.example.entity.MetricDefinition;
import org.apache.ibatis.annotations.Param;

import java.util.List;

public interface MetricDefinitionMapper {

    int insert(MetricDefinition metricDefinition);

    void updateById(MetricDefinition metricDefinition);

    void deleteById(Integer id);

    MetricDefinition selectByDatasetIdAndMetricCode(@Param("datasetId") Integer datasetId, @Param("metricCode") String metricCode);

    List<MetricDefinition> selectAll(MetricDefinition metricDefinition);
}
