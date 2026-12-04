package com.example.controller;

import com.example.common.Result;
import com.example.entity.Dataset;
import com.example.service.DatasetService;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/dataset")
public class DatasetController {

    @Resource
    private DatasetService datasetService;

    @PostMapping("/add")
    public Result add(@RequestBody Dataset dataset) {
        datasetService.add(dataset);
        return Result.success();
    }

    @PutMapping("/update")
    public Result update(@RequestBody Dataset dataset) {
        datasetService.updateById(dataset);
        return Result.success();
    }

    @DeleteMapping("/delete/{id}")
    public Result delete(@PathVariable Integer id) {
        datasetService.deleteById(id);
        return Result.success();
    }

    @DeleteMapping("/delete/batch")
    public Result deleteBatch(@RequestBody List<Integer> ids) {
        datasetService.deleteBatch(ids);
        return Result.success();
    }

    @GetMapping("/selectAll")
    public Result selectAll(Dataset dataset) {
        List<Dataset> list = datasetService.selectAll(dataset);
        return Result.success(list);
    }

    @GetMapping("/selectPage")
    public Result selectPage(Dataset dataset,
                             @RequestParam(defaultValue = "1") Integer pageNum,
                             @RequestParam(defaultValue = "10") Integer pageSize) {
        PageInfo<Dataset> pageInfo = datasetService.selectPage(dataset, pageNum, pageSize);
        return Result.success(pageInfo);
    }
}
