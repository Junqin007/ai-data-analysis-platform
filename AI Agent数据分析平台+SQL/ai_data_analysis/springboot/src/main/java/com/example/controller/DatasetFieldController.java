package com.example.controller;

import com.example.common.Result;
import com.example.entity.DatasetField;
import com.example.service.DatasetFieldService;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/datasetField")
public class DatasetFieldController {

    @Resource
    private DatasetFieldService datasetFieldService;

    @PostMapping("/add")
    public Result add(@RequestBody DatasetField datasetField) {
        datasetFieldService.add(datasetField);
        return Result.success();
    }

    @PutMapping("/update")
    public Result update(@RequestBody DatasetField datasetField) {
        datasetFieldService.updateById(datasetField);
        return Result.success();
    }

    @DeleteMapping("/delete/{id}")
    public Result delete(@PathVariable Integer id) {
        datasetFieldService.deleteById(id);
        return Result.success();
    }

    @DeleteMapping("/delete/batch")
    public Result deleteBatch(@RequestBody List<Integer> ids) {
        datasetFieldService.deleteBatch(ids);
        return Result.success();
    }

    @GetMapping("/selectPage")
    public Result selectPage(DatasetField datasetField,
                             @RequestParam(defaultValue = "1") Integer pageNum,
                             @RequestParam(defaultValue = "10") Integer pageSize) {
        PageInfo<DatasetField> pageInfo = datasetFieldService.selectPage(datasetField, pageNum, pageSize);
        return Result.success(pageInfo);
    }
}
