package com.example.service;

import cn.hutool.core.date.DateUtil;
import cn.hutool.core.util.ObjectUtil;
import cn.hutool.core.util.StrUtil;
import com.example.common.enums.ResultCodeEnum;
import com.example.entity.MetricDefinition;
import com.example.exception.CustomException;
import com.example.mapper.MetricDefinitionMapper;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class MetricDefinitionService {

    @Resource
    private MetricDefinitionMapper metricDefinitionMapper;

    public void add(MetricDefinition metricDefinition) {
        validateMetric(metricDefinition);
        MetricDefinition dbMetric = metricDefinitionMapper.selectByDatasetIdAndMetricCode(metricDefinition.getDatasetId(), metricDefinition.getMetricCode());
        if (ObjectUtil.isNotNull(dbMetric)) {
            throw new CustomException("5009", "当前数据集中指标编码已存在");
        }
        fillDefault(metricDefinition, true);
        metricDefinitionMapper.insert(metricDefinition);
    }

    public void updateById(MetricDefinition metricDefinition) {
        validateMetric(metricDefinition);
        MetricDefinition dbMetric = metricDefinitionMapper.selectByDatasetIdAndMetricCode(metricDefinition.getDatasetId(), metricDefinition.getMetricCode());
        if (ObjectUtil.isNotNull(dbMetric) && !dbMetric.getId().equals(metricDefinition.getId())) {
            throw new CustomException("5009", "当前数据集中指标编码已存在");
        }
        fillDefault(metricDefinition, false);
        metricDefinitionMapper.updateById(metricDefinition);
    }

    public void deleteById(Integer id) {
        metricDefinitionMapper.deleteById(id);
    }

    public void deleteBatch(List<Integer> ids) {
        for (Integer id : ids) {
            metricDefinitionMapper.deleteById(id);
        }
    }

    public PageInfo<MetricDefinition> selectPage(MetricDefinition metricDefinition, Integer pageNum, Integer pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        List<MetricDefinition> list = metricDefinitionMapper.selectAll(metricDefinition);
        return PageInfo.of(list);
    }

    private void validateMetric(MetricDefinition metricDefinition) {
        if (ObjectUtil.isNull(metricDefinition.getDatasetId()) || StrUtil.isBlank(metricDefinition.getMetricName()) || StrUtil.isBlank(metricDefinition.getMetricCode())) {
            throw new CustomException(ResultCodeEnum.PARAM_LOST_ERROR);
        }
    }

    private void fillDefault(MetricDefinition metricDefinition, boolean create) {
        if (StrUtil.isBlank(metricDefinition.getStatus())) {
            metricDefinition.setStatus("启用");
        }
        if (ObjectUtil.isNull(metricDefinition.getSort())) {
            metricDefinition.setSort(1);
        }
        String now = DateUtil.now();
        if (create) {
            metricDefinition.setCreateTime(now);
        }
        metricDefinition.setUpdateTime(now);
    }
}
