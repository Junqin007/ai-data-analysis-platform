package com.example.mapper;

import com.example.entity.AgentPlan;
import org.apache.ibatis.annotations.Select;

import java.util.List;

public interface AgentPlanMapper {
    int insert(AgentPlan agentPlan);
    int updateById(AgentPlan agentPlan);
    void deleteById(Integer id);
    @Select("select * from agent_plan where id = #{id}")
    AgentPlan selectById(Integer id);
    List<AgentPlan> selectAll(AgentPlan agentPlan);
}
