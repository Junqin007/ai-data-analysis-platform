package com.example.mapper;

import com.example.entity.Dataset;
import org.apache.ibatis.annotations.Select;

import java.util.List;

public interface DatasetMapper {

    int insert(Dataset dataset);

    void updateById(Dataset dataset);

    void deleteById(Integer id);

    @Select("select * from dataset where id = #{id}")
    Dataset selectById(Integer id);

    @Select("select * from dataset where name = #{name}")
    Dataset selectByName(String name);

    List<Dataset> selectAll(Dataset dataset);
}
