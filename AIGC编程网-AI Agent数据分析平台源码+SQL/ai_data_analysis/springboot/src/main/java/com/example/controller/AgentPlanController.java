package com.example.controller;

import com.example.common.Result;
import com.example.entity.AgentPlan;
import com.example.entity.AgentPlanRequest;
import com.example.service.AgentPlanService;
import com.example.service.AccessControlService;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/agentPlan")
public class AgentPlanController {

    @Resource
    private AgentPlanService agentPlanService;
    @Resource
    private AccessControlService accessControlService;

    @PostMapping("/generate")
    public Result generate(@RequestBody AgentPlanRequest request) {
        accessControlService.requireConversationAccess(request.getConversationId(), request.getDatasetId());
        return Result.success(agentPlanService.generatePlan(request));
    }

    @GetMapping("/selectAll")
    public Result selectAll(AgentPlan agentPlan) {
        return Result.success(agentPlanService.selectAll(agentPlan));
    }

    @GetMapping("/selectPage")
    public Result selectPage(AgentPlan agentPlan,
                             @RequestParam(defaultValue = "1") Integer pageNum,
                             @RequestParam(defaultValue = "10") Integer pageSize) {
        PageInfo<AgentPlan> pageInfo = agentPlanService.selectPage(agentPlan, pageNum, pageSize);
        return Result.success(pageInfo);
    }

    @DeleteMapping("/delete/{id}")
    public Result delete(@PathVariable Integer id) {
        accessControlService.requirePlanAccess(id);
        agentPlanService.deleteById(id);
        return Result.success();
    }
}
