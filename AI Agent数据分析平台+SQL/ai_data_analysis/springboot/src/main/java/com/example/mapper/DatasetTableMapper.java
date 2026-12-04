package com.example.mapper;

import com.example.entity.DatasetTable;
import org.apache.ibatis.annotations.Param;

import java.util.List;

public interface DatasetTableMapper {

    int insert(DatasetTable datasetTable);

    void updateById(DatasetTable datasetTable);

    void deleteById(Integer id);

    DatasetTable selectByDatasetIdAndTableName(@Param("datasetId") Integer datasetId, @Param("tableName") String tableName);

    List<DatasetTable> selectAll(DatasetTable datasetTable);
}
