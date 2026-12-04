package com.example.controller;

import com.example.common.Result;
import com.example.entity.AgentExecutionStep;
import com.example.service.AgentExecutionStepService;
import com.example.service.AccessControlService;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/agentExecutionStep")
public class AgentExecutionStepController {

    @Resource
    private AgentExecutionStepService agentExecutionStepService;
    @Resource
    private AccessControlService accessControlService;

    @PostMapping("/executePlan/{planId}")
    public Result executePlan(@PathVariable Integer planId) {
        accessControlService.requirePlanAccess(planId);
        return Result.success(agentExecutionStepService.executePlan(planId));
    }

    @GetMapping("/selectAll")
    public Result selectAll(AgentExecutionStep agentExecutionStep) {
        if (agentExecutionStep.getPlanId() == null) {
            accessControlService.requireAdmin();
        } else {
            accessControlService.requirePlanAccess(agentExecutionStep.getPlanId());
        }
        return Result.success(agentExecutionStepService.selectAll(agentExecutionStep));
    }

}
