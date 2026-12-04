package com.example.controller;

import com.example.common.Result;
import com.example.entity.AnalysisReport;
import com.example.entity.AnalysisReportRequest;
import com.example.service.AnalysisReportService;
import com.example.service.AccessControlService;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/analysisReport")
public class AnalysisReportController {

    @Resource
    private AnalysisReportService analysisReportService;
    @Resource
    private AccessControlService accessControlService;

    @PostMapping("/generate")
    public Result generate(@RequestBody AnalysisReportRequest request) {
        accessControlService.requirePlanAccess(request.getPlanId());
        return Result.success(analysisReportService.generateReport(request));
    }

    @GetMapping("/selectPage")
    public Result selectPage(AnalysisReport analysisReport,
                             @RequestParam(defaultValue = "1") Integer pageNum,
                             @RequestParam(defaultValue = "10") Integer pageSize) {
        PageInfo<AnalysisReport> pageInfo = analysisReportService.selectPage(analysisReport, pageNum, pageSize);
        return Result.success(pageInfo);
    }

    @GetMapping("/detail/{id}")
    public Result detail(@PathVariable Integer id) {
        accessControlService.requireReportAccess(id);
        return Result.success(analysisReportService.selectDetail(id));
    }

    @DeleteMapping("/delete/{id}")
    public Result delete(@PathVariable Integer id) {
        accessControlService.requireReportAccess(id);
        analysisReportService.deleteById(id);
        return Result.success();
    }
}
