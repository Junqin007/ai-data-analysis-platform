package com.example.controller;

import com.example.common.Result;
import com.example.entity.DatasetTable;
import com.example.service.DatasetTableService;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/datasetTable")
public class DatasetTableController {

    @Resource
    private DatasetTableService datasetTableService;

    @PostMapping("/add")
    public Result add(@RequestBody DatasetTable datasetTable) {
        datasetTableService.add(datasetTable);
        return Result.success();
    }

    @PutMapping("/update")
    public Result update(@RequestBody DatasetTable datasetTable) {
        datasetTableService.updateById(datasetTable);
        return Result.success();
    }

    @DeleteMapping("/delete/{id}")
    public Result delete(@PathVariable Integer id) {
        datasetTableService.deleteById(id);
        return Result.success();
    }

    @DeleteMapping("/delete/batch")
    public Result deleteBatch(@RequestBody List<Integer> ids) {
        datasetTableService.deleteBatch(ids);
        return Result.success();
    }

    @GetMapping("/selectAll")
    public Result selectAll(DatasetTable datasetTable) {
        List<DatasetTable> list = datasetTableService.selectAll(datasetTable);
        return Result.success(list);
    }

    @GetMapping("/selectPage")
    public Result selectPage(DatasetTable datasetTable,
                             @RequestParam(defaultValue = "1") Integer pageNum,
                             @RequestParam(defaultValue = "10") Integer pageSize) {
        PageInfo<DatasetTable> pageInfo = datasetTableService.selectPage(datasetTable, pageNum, pageSize);
        return Result.success(pageInfo);
    }
}
