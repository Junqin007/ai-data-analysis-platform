package com.example.controller;

import com.example.common.Result;
import com.example.entity.AnalysisConversation;
import com.example.service.AnalysisConversationService;
import com.example.service.AccessControlService;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/analysisConversation")
public class AnalysisConversationController {

    @Resource
    private AnalysisConversationService analysisConversationService;
    @Resource
    private AccessControlService accessControlService;

    @PostMapping("/add")
    public Result add(@RequestBody AnalysisConversation analysisConversation) {
        analysisConversationService.add(analysisConversation);
        return Result.success();
    }

    @PutMapping("/update")
    public Result update(@RequestBody AnalysisConversation analysisConversation) {
        accessControlService.requireConversationAccess(analysisConversation.getId());
        analysisConversationService.updateById(analysisConversation);
        return Result.success();
    }

    @DeleteMapping("/delete/{id}")
    public Result delete(@PathVariable Integer id) {
        accessControlService.requireConversationAccess(id);
        analysisConversationService.deleteById(id);
        return Result.success();
    }

    @DeleteMapping("/delete/batch")
    public Result deleteBatch(@RequestBody List<Integer> ids) {
        ids.forEach(accessControlService::requireConversationAccess);
        analysisConversationService.deleteBatch(ids);
        return Result.success();
    }

    @GetMapping("/selectAll")
    public Result selectAll(AnalysisConversation analysisConversation) {
        return Result.success(analysisConversationService.selectAll(analysisConversation));
    }

    @GetMapping("/selectPage")
    public Result selectPage(AnalysisConversation analysisConversation,
                             @RequestParam(defaultValue = "1") Integer pageNum,
                             @RequestParam(defaultValue = "10") Integer pageSize) {
        PageInfo<AnalysisConversation> pageInfo = analysisConversationService.selectPage(analysisConversation, pageNum, pageSize);
        return Result.success(pageInfo);
    }
}
