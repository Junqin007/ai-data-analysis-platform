package com.example.mapper;

import com.example.entity.DatasetField;
import org.apache.ibatis.annotations.Param;

import java.util.List;

public interface DatasetFieldMapper {

    int insert(DatasetField datasetField);

    void updateById(DatasetField datasetField);

    void deleteById(Integer id);

    DatasetField selectByTableIdAndFieldName(@Param("tableId") Integer tableId, @Param("fieldName") String fieldName);

    List<DatasetField> selectAll(DatasetField datasetField);
}
