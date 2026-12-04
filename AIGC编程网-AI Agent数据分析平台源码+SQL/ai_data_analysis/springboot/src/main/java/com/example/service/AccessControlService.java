package com.example.service;

import cn.hutool.core.util.ObjectUtil;
import com.example.entity.AnalysisConversation;
import com.example.entity.AnalysisQuery;
import com.example.entity.AnalysisReport;
import com.example.entity.AgentPlan;
import com.example.entity.User;
import com.example.exception.CustomException;
import com.example.mapper.AnalysisConversationMapper;
import com.example.mapper.AnalysisQueryMapper;
import com.example.mapper.AnalysisReportMapper;
import com.example.mapper.AgentPlanMapper;
import com.example.utils.TokenUtils;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;

@Service
public class AccessControlService {

    @Resource
    private AnalysisConversationMapper analysisConversationMapper;
    @Resource
    private AnalysisQueryMapper analysisQueryMapper;
    @Resource
    private AgentPlanMapper agentPlanMapper;
    @Resource
    private AnalysisReportMapper analysisReportMapper;

    public User currentUser() {
        User user = TokenUtils.getCurrentUser();
        if (ObjectUtil.isNull(user)) {
            throw new CustomException("401", "请先登录");
        }
        return user;
    }

    public boolean isAdmin() {
        return "ADMIN".equals(currentUser().getRole());
    }

    public void requireAdmin() {
        if (!isAdmin()) {
            throw forbidden();
        }
    }

    public Integer currentUserIdForDataScope() {
        User user = currentUser();
        return "ADMIN".equals(user.getRole()) ? null : user.getId();
    }

    public void requireConversationAccess(Integer conversationId) {
        requireConversationAccess(conversationId, null);
    }

    public void requireConversationAccess(Integer conversationId, Integer datasetId) {
        if (conversationId == null) {
            if (!isAdmin()) {
                throw new CustomException("403", "普通用户必须选择自己的分析会话");
            }
            return;
        }
        AnalysisConversation conversation = analysisConversationMapper.selectById(conversationId);
        if (conversation == null) {
            throw new CustomException("5025", "分析会话不存在");
        }
        User user = currentUser();
        if (!"ADMIN".equals(user.getRole()) && !ObjectUtil.equal(conversation.getUserId(), user.getId())) {
            throw forbidden();
        }
        if (datasetId != null && !ObjectUtil.equal(conversation.getDatasetId(), datasetId)) {
            throw new CustomException("5026", "分析会话与数据集不一致");
        }
    }

    public void requirePlanAccess(Integer planId) {
        AgentPlan plan = agentPlanMapper.selectById(planId);
        if (plan == null) {
            throw new CustomException("5022", "分析计划不存在");
        }
        requireConversationAccess(plan.getConversationId(), plan.getDatasetId());
    }

    public void requireAnalysisQueryAccess(Integer queryId) {
        AnalysisQuery query = analysisQueryMapper.selectById(queryId);
        if (query == null) {
            throw new CustomException("5017", "分析记录不存在");
        }
        User user = currentUser();
        if ("ADMIN".equals(user.getRole()) || ObjectUtil.equal(query.getUserId(), user.getId())) {
            return;
        }
        if (query.getConversationId() != null) {
            requireConversationAccess(query.getConversationId(), query.getDatasetId());
            return;
        }
        throw forbidden();
    }

    public void requireReportAccess(Integer reportId) {
        AnalysisReport report = analysisReportMapper.selectById(reportId);
        if (report == null) {
            throw new CustomException("5024", "分析报告不存在");
        }
        User user = currentUser();
        if ("ADMIN".equals(user.getRole()) || ObjectUtil.equal(report.getUserId(), user.getId())) {
            return;
        }
        if (report.getConversationId() != null) {
            requireConversationAccess(report.getConversationId(), report.getDatasetId());
            return;
        }
        throw forbidden();
    }

    private CustomException forbidden() {
        return new CustomException("403", "无权限访问该数据或执行该操作");
    }
}
