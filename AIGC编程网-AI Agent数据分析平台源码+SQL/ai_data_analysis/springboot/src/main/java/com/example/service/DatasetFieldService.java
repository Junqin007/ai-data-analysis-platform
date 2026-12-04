package com.example.service;

import cn.hutool.core.date.DateUtil;
import cn.hutool.core.util.ObjectUtil;
import cn.hutool.core.util.StrUtil;
import com.example.common.enums.ResultCodeEnum;
import com.example.entity.DatasetField;
import com.example.exception.CustomException;
import com.example.mapper.DatasetFieldMapper;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class DatasetFieldService {

    @Resource
    private DatasetFieldMapper datasetFieldMapper;

    public void add(DatasetField datasetField) {
        validateDatasetField(datasetField);
        DatasetField dbField = datasetFieldMapper.selectByTableIdAndFieldName(datasetField.getTableId(), datasetField.getFieldName());
        if (ObjectUtil.isNotNull(dbField)) {
            throw new CustomException("5008", "当前数据表中字段名已存在");
        }
        fillDefault(datasetField, true);
        datasetFieldMapper.insert(datasetField);
    }

    public void updateById(DatasetField datasetField) {
        validateDatasetField(datasetField);
        DatasetField dbField = datasetFieldMapper.selectByTableIdAndFieldName(datasetField.getTableId(), datasetField.getFieldName());
        if (ObjectUtil.isNotNull(dbField) && !dbField.getId().equals(datasetField.getId())) {
            throw new CustomException("5008", "当前数据表中字段名已存在");
        }
        fillDefault(datasetField, false);
        datasetFieldMapper.updateById(datasetField);
    }

    public void deleteById(Integer id) {
        datasetFieldMapper.deleteById(id);
    }

    public void deleteBatch(List<Integer> ids) {
        for (Integer id : ids) {
            datasetFieldMapper.deleteById(id);
        }
    }

    public PageInfo<DatasetField> selectPage(DatasetField datasetField, Integer pageNum, Integer pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        List<DatasetField> list = datasetFieldMapper.selectAll(datasetField);
        return PageInfo.of(list);
    }

    private void validateDatasetField(DatasetField datasetField) {
        if (ObjectUtil.isNull(datasetField.getDatasetId()) || ObjectUtil.isNull(datasetField.getTableId()) || StrUtil.isBlank(datasetField.getFieldName())) {
            throw new CustomException(ResultCodeEnum.PARAM_LOST_ERROR);
        }
    }

    private void fillDefault(DatasetField datasetField, boolean create) {
        if (StrUtil.isBlank(datasetField.getQueryEnabled())) {
            datasetField.setQueryEnabled("是");
        }
        if (StrUtil.isBlank(datasetField.getAggregateEnabled())) {
            datasetField.setAggregateEnabled("否");
        }
        if (ObjectUtil.isNull(datasetField.getSort())) {
            datasetField.setSort(1);
        }
        String now = DateUtil.now();
        if (create) {
            datasetField.setCreateTime(now);
        }
        datasetField.setUpdateTime(now);
    }
}
