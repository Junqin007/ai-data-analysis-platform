package com.example.service;

import cn.hutool.core.date.DateUtil;
import cn.hutool.core.util.ObjectUtil;
import cn.hutool.core.util.StrUtil;
import com.example.common.enums.ResultCodeEnum;
import com.example.entity.Dataset;
import com.example.exception.CustomException;
import com.example.mapper.DatasetMapper;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class DatasetService {

    @Resource
    private DatasetMapper datasetMapper;
    @Resource
    private AccessControlService accessControlService;

    public void add(Dataset dataset) {
        validateDataset(dataset);
        Dataset dbDataset = datasetMapper.selectByName(dataset.getName());
        if (ObjectUtil.isNotNull(dbDataset)) {
            throw new CustomException("5006", "数据集名称已存在");
        }
        if (StrUtil.isBlank(dataset.getStatus())) {
            dataset.setStatus("启用");
        }
        if (ObjectUtil.isNull(dataset.getSort())) {
            dataset.setSort(1);
        }
        String now = DateUtil.now();
        dataset.setCreateTime(now);
        dataset.setUpdateTime(now);
        datasetMapper.insert(dataset);
    }

    public void updateById(Dataset dataset) {
        validateDataset(dataset);
        Dataset dbDataset = datasetMapper.selectByName(dataset.getName());
        if (ObjectUtil.isNotNull(dbDataset) && !dbDataset.getId().equals(dataset.getId())) {
            throw new CustomException("5006", "数据集名称已存在");
        }
        dataset.setUpdateTime(DateUtil.now());
        datasetMapper.updateById(dataset);
    }

    public void deleteById(Integer id) {
        datasetMapper.deleteById(id);
    }

    public void deleteBatch(List<Integer> ids) {
        for (Integer id : ids) {
            datasetMapper.deleteById(id);
        }
    }

    public List<Dataset> selectAll(Dataset dataset) {
        if (!accessControlService.isAdmin()) {
            dataset.setStatus("启用");
        }
        return datasetMapper.selectAll(dataset);
    }

    public PageInfo<Dataset> selectPage(Dataset dataset, Integer pageNum, Integer pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        List<Dataset> list = datasetMapper.selectAll(dataset);
        return PageInfo.of(list);
    }

    private void validateDataset(Dataset dataset) {
        if (StrUtil.isBlank(dataset.getName()) || StrUtil.isBlank(dataset.getTableName())) {
            throw new CustomException(ResultCodeEnum.PARAM_LOST_ERROR);
        }
    }
}
