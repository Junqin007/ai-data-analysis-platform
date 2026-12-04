package com.example.controller;

import com.example.common.Result;
import com.example.entity.AnalysisQuery;
import com.example.entity.AnalysisRequest;
import com.example.service.AnalysisQueryService;
import com.example.service.AccessControlService;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/analysisQuery")
public class AnalysisQueryController {

    @Resource
    private AnalysisQueryService analysisQueryService;
    @Resource
    private AccessControlService accessControlService;

    @PostMapping("/recognizeIntent")
    public Result recognizeIntent(@RequestBody AnalysisRequest request) {
        accessControlService.requireConversationAccess(request.getConversationId(), request.getDatasetId());
        AnalysisQuery analysisQuery = analysisQueryService.recognizeIntent(request);
        return Result.success(analysisQuery);
    }

    @PostMapping("/generateSql")
    public Result generateSql(@RequestBody AnalysisRequest request) {
        accessControlService.requireConversationAccess(request.getConversationId(), request.getDatasetId());
        if (request.getId() != null) {
            accessControlService.requireAnalysisQueryAccess(request.getId());
        }
        AnalysisQuery analysisQuery = analysisQueryService.generateSql(request);
        return Result.success(analysisQuery);
    }

    @PostMapping("/validateAndExecute/{id}")
    public Result validateAndExecute(@PathVariable Integer id) {
        accessControlService.requireAnalysisQueryAccess(id);
        AnalysisQuery analysisQuery = analysisQueryService.validateAndExecute(id);
        return Result.success(analysisQuery);
    }

    @PostMapping("/correctSql/{id}")
    public Result correctSql(@PathVariable Integer id) {
        accessControlService.requireAnalysisQueryAccess(id);
        AnalysisQuery analysisQuery = analysisQueryService.correctSql(id);
        return Result.success(analysisQuery);
    }

    @PostMapping("/recommendChart/{id}")
    public Result recommendChart(@PathVariable Integer id) {
        accessControlService.requireAnalysisQueryAccess(id);
        AnalysisQuery analysisQuery = analysisQueryService.recommendChart(id);
        return Result.success(analysisQuery);
    }

    @PostMapping("/generateInsight/{id}")
    public Result generateInsight(@PathVariable Integer id) {
        accessControlService.requireAnalysisQueryAccess(id);
        AnalysisQuery analysisQuery = analysisQueryService.generateInsight(id);
        return Result.success(analysisQuery);
    }

    @DeleteMapping("/delete/{id}")
    public Result delete(@PathVariable Integer id) {
        accessControlService.requireAnalysisQueryAccess(id);
        analysisQueryService.deleteById(id);
        return Result.success();
    }

    @DeleteMapping("/delete/batch")
    public Result deleteBatch(@RequestBody List<Integer> ids) {
        ids.forEach(accessControlService::requireAnalysisQueryAccess);
        analysisQueryService.deleteBatch(ids);
        return Result.success();
    }

    @GetMapping("/selectPage")
    public Result selectPage(AnalysisQuery analysisQuery,
                             @RequestParam(defaultValue = "1") Integer pageNum,
                             @RequestParam(defaultValue = "10") Integer pageSize) {
        PageInfo<AnalysisQuery> pageInfo = analysisQueryService.selectPage(analysisQuery, pageNum, pageSize);
        return Result.success(pageInfo);
    }
}
