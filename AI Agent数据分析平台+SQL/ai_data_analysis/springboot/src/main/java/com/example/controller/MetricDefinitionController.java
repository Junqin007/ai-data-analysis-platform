package com.example.controller;

import com.example.common.Result;
import com.example.entity.MetricDefinition;
import com.example.service.MetricDefinitionService;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/metricDefinition")
public class MetricDefinitionController {

    @Resource
    private MetricDefinitionService metricDefinitionService;

    @PostMapping("/add")
    public Result add(@RequestBody MetricDefinition metricDefinition) {
        metricDefinitionService.add(metricDefinition);
        return Result.success();
    }

    @PutMapping("/update")
    public Result update(@RequestBody MetricDefinition metricDefinition) {
        metricDefinitionService.updateById(metricDefinition);
        return Result.success();
    }

    @DeleteMapping("/delete/{id}")
    public Result delete(@PathVariable Integer id) {
        metricDefinitionService.deleteById(id);
        return Result.success();
    }

    @DeleteMapping("/delete/batch")
    public Result deleteBatch(@RequestBody List<Integer> ids) {
        metricDefinitionService.deleteBatch(ids);
        return Result.success();
    }

    @GetMapping("/selectPage")
    public Result selectPage(MetricDefinition metricDefinition,
                             @RequestParam(defaultValue = "1") Integer pageNum,
                             @RequestParam(defaultValue = "10") Integer pageSize) {
        PageInfo<MetricDefinition> pageInfo = metricDefinitionService.selectPage(metricDefinition, pageNum, pageSize);
        return Result.success(pageInfo);
    }
}
