package com.example.service;

import cn.hutool.core.date.DateUtil;
import cn.hutool.core.util.ObjectUtil;
import cn.hutool.core.util.StrUtil;
import com.example.common.enums.ResultCodeEnum;
import com.example.entity.DatasetTable;
import com.example.exception.CustomException;
import com.example.mapper.DatasetTableMapper;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class DatasetTableService {

    @Resource
    private DatasetTableMapper datasetTableMapper;

    public void add(DatasetTable datasetTable) {
        validateDatasetTable(datasetTable);
        DatasetTable dbTable = datasetTableMapper.selectByDatasetIdAndTableName(datasetTable.getDatasetId(), datasetTable.getTableName());
        if (ObjectUtil.isNotNull(dbTable)) {
            throw new CustomException("5007", "当前数据集中表名已存在");
        }
        fillDefault(datasetTable, true);
        datasetTableMapper.insert(datasetTable);
    }

    public void updateById(DatasetTable datasetTable) {
        validateDatasetTable(datasetTable);
        DatasetTable dbTable = datasetTableMapper.selectByDatasetIdAndTableName(datasetTable.getDatasetId(), datasetTable.getTableName());
        if (ObjectUtil.isNotNull(dbTable) && !dbTable.getId().equals(datasetTable.getId())) {
            throw new CustomException("5007", "当前数据集中表名已存在");
        }
        fillDefault(datasetTable, false);
        datasetTableMapper.updateById(datasetTable);
    }

    public void deleteById(Integer id) {
        datasetTableMapper.deleteById(id);
    }

    public void deleteBatch(List<Integer> ids) {
        for (Integer id : ids) {
            datasetTableMapper.deleteById(id);
        }
    }

    public List<DatasetTable> selectAll(DatasetTable datasetTable) {
        return datasetTableMapper.selectAll(datasetTable);
    }

    public PageInfo<DatasetTable> selectPage(DatasetTable datasetTable, Integer pageNum, Integer pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        List<DatasetTable> list = datasetTableMapper.selectAll(datasetTable);
        return PageInfo.of(list);
    }

    private void validateDatasetTable(DatasetTable datasetTable) {
        if (ObjectUtil.isNull(datasetTable.getDatasetId()) || StrUtil.isBlank(datasetTable.getTableName())) {
            throw new CustomException(ResultCodeEnum.PARAM_LOST_ERROR);
        }
    }

    private void fillDefault(DatasetTable datasetTable, boolean create) {
        if (StrUtil.isBlank(datasetTable.getStatus())) {
            datasetTable.setStatus("启用");
        }
        if (ObjectUtil.isNull(datasetTable.getSort())) {
            datasetTable.setSort(1);
        }
        String now = DateUtil.now();
        if (create) {
            datasetTable.setCreateTime(now);
        }
        datasetTable.setUpdateTime(now);
    }
}
