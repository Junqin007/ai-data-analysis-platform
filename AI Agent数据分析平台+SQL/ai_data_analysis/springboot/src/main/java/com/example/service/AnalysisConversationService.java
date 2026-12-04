package com.example.service;

import cn.hutool.core.date.DateUtil;
import cn.hutool.core.util.ObjectUtil;
import cn.hutool.core.util.StrUtil;
import com.example.common.enums.ResultCodeEnum;
import com.example.entity.AnalysisConversation;
import com.example.entity.User;
import com.example.exception.CustomException;
import com.example.mapper.AnalysisConversationMapper;
import com.example.utils.TokenUtils;
import com.github.pagehelper.PageHelper;
import com.github.pagehelper.PageInfo;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class AnalysisConversationService {

    @Resource
    private AnalysisConversationMapper analysisConversationMapper;
    @Resource
    private AccessControlService accessControlService;

    public void add(AnalysisConversation analysisConversation) {
        if (ObjectUtil.isNull(analysisConversation.getDatasetId()) || StrUtil.isBlank(analysisConversation.getTitle())) {
            throw new CustomException(ResultCodeEnum.PARAM_LOST_ERROR);
        }
        User currentUser = TokenUtils.getCurrentUser();
        if (ObjectUtil.isNotNull(currentUser)) {
            analysisConversation.setUserId(currentUser.getId());
        }
        if (StrUtil.isBlank(analysisConversation.getStatus())) {
            analysisConversation.setStatus("进行中");
        }
        String now = DateUtil.now();
        analysisConversation.setCreateTime(now);
        analysisConversation.setUpdateTime(now);
        analysisConversationMapper.insert(analysisConversation);
    }

    public void updateById(AnalysisConversation analysisConversation) {
        analysisConversation.setUpdateTime(DateUtil.now());
        analysisConversationMapper.updateById(analysisConversation);
    }

    public void deleteById(Integer id) {
        analysisConversationMapper.deleteById(id);
    }

    public void deleteBatch(List<Integer> ids) {
        for (Integer id : ids) {
            analysisConversationMapper.deleteById(id);
        }
    }

    public List<AnalysisConversation> selectAll(AnalysisConversation analysisConversation) {
        Integer userId = accessControlService.currentUserIdForDataScope();
        if (userId != null) {
            analysisConversation.setUserId(userId);
        }
        return analysisConversationMapper.selectAll(analysisConversation);
    }

    public PageInfo<AnalysisConversation> selectPage(AnalysisConversation analysisConversation, Integer pageNum, Integer pageSize) {
        Integer userId = accessControlService.currentUserIdForDataScope();
        if (userId != null) {
            analysisConversation.setUserId(userId);
        }
        PageHelper.startPage(pageNum, pageSize);
        List<AnalysisConversation> list = analysisConversationMapper.selectAll(analysisConversation);
        return PageInfo.of(list);
    }
}
