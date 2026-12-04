<template>
  <div class="manager-container">
    <div class="manager-header">
      <div class="manager-header-left">
        <img src="@/assets/imgs/logo.png" alt="">
        <div class="title">AI Agent 数据分析平台</div>
      </div>
      <div class="manager-header-center">
        <el-breadcrumb separator="/">
          <el-breadcrumb-item :to="{ path: '/manager/home' }">首页</el-breadcrumb-item>
          <el-breadcrumb-item>{{ router.currentRoute.value.meta.name }}</el-breadcrumb-item>
        </el-breadcrumb>
      </div>
      <div class="manager-header-right">
        <el-dropdown style="cursor: pointer">
          <div style="padding-right: 20px; display: flex; align-items: center">
            <img style="width: 40px; height: 40px; border-radius: 50%;" :src="data.user.avatar" alt="">
            <span style="margin-left: 5px">{{ data.user.name }}</span><el-icon><arrow-down /></el-icon>
          </div>
          <template #dropdown>
            <el-dropdown-menu>
              <el-dropdown-item @click="router.push('/manager/person')">个人资料</el-dropdown-item>
              <el-dropdown-item @click="router.push('/manager/password')">修改密码</el-dropdown-item>
              <el-dropdown-item @click="logout">退出登录</el-dropdown-item>
            </el-dropdown-menu>
          </template>
        </el-dropdown>
      </div>
    </div>
    <!-- 下面部分开始 -->
    <div style="display: flex">
      <div class="manager-main-left">
        <el-menu :default-active="router.currentRoute.value.path"
                 :default-openeds="['1', '2']"
                 router
        >
          <el-menu-item index="/manager/home">
            <el-icon><HomeFilled /></el-icon>
            <span>系统首页</span>
          </el-menu-item>
          <el-menu-item v-if="data.user.role === 'ADMIN'" index="/manager/user">
            <el-icon><User /></el-icon>
            <span>用户管理</span>
          </el-menu-item>
          <el-menu-item v-if="data.user.role === 'ADMIN'" index="/manager/dataset">
            <el-icon><DataAnalysis /></el-icon>
            <span>数据集管理</span>
          </el-menu-item>
          <el-menu-item v-if="data.user.role === 'ADMIN'" index="/manager/datasetTable">
            <el-icon><Tickets /></el-icon>
            <span>数据表管理</span>
          </el-menu-item>
          <el-menu-item v-if="data.user.role === 'ADMIN'" index="/manager/datasetField">
            <el-icon><Grid /></el-icon>
            <span>字段语义管理</span>
          </el-menu-item>
          <el-menu-item v-if="data.user.role === 'ADMIN'" index="/manager/metricDefinition">
            <el-icon><TrendCharts /></el-icon>
            <span>指标口径管理</span>
          </el-menu-item>
          <el-menu-item v-if="data.user.role === 'ADMIN'" index="/manager/aiModelConfig">
            <el-icon><Connection /></el-icon>
            <span>AI模型配置</span>
          </el-menu-item>
          <el-menu-item v-if="data.user.role === 'ADMIN'" index="/manager/promptTemplate">
            <el-icon><Memo /></el-icon>
            <span>Prompt模板管理</span>
          </el-menu-item>
          <el-menu-item index="/manager/analysisConversation">
            <el-icon><ChatLineRound /></el-icon>
            <span>多轮分析会话</span>
          </el-menu-item>
          <el-menu-item index="/manager/analysisQuery">
            <el-icon><Monitor /></el-icon>
            <span>AI数据分析</span>
          </el-menu-item>
          <el-menu-item index="/manager/agentPlan">
            <el-icon><Operation /></el-icon>
            <span>Agent分析计划</span>
          </el-menu-item>
          <el-menu-item index="/manager/agentExecution">
            <el-icon><List /></el-icon>
            <span>Agent执行追踪</span>
          </el-menu-item>
          <el-menu-item index="/manager/analysisReport">
            <el-icon><Document /></el-icon>
            <span>分析报告</span>
          </el-menu-item>
          <el-menu-item @click="logout">
            <el-icon><SwitchButton /></el-icon>
            <span>退出系统</span>
          </el-menu-item>
        </el-menu>
      </div>
      <div class="manager-main-right">
        <RouterView @updateUser="updateUser" />
      </div>
    </div>
    <!-- 下面部分结束 -->


  </div>
</template>

<script setup>
import { reactive } from "vue";
import router from "@/router/index.js";
import {ElMessage} from "element-plus";

const data = reactive({
  user: JSON.parse(localStorage.getItem('sys-user') || '{}')
})

const logout = () => {
  localStorage.removeItem('sys-user')
  router.push('/login')
}

const updateUser = () => {
  data.user =  JSON.parse(localStorage.getItem('sys-user') || '{}')
}

if (!data.user.id) {
  logout()
  ElMessage.error('请登录！')
}
</script>

<style scoped>
@import "@/assets/css/manager.css";
</style>
