import { createRouter, createWebHistory } from 'vue-router'

import Login from '@/views/Login.vue'
import Register from '@/views/Register.vue'
import FourOFour from '@/views/404.vue'

import Home from '@/views/manager/Home.vue'
import User from '@/views/manager/User.vue'
import Person from '@/views/manager/Person.vue'
import Password from '@/views/manager/Password.vue'
import Dataset from '@/views/manager/Dataset.vue'
import DatasetTable from '@/views/manager/DatasetTable.vue'
import DatasetField from '@/views/manager/DatasetField.vue'
import MetricDefinition from '@/views/manager/MetricDefinition.vue'
import AiModelConfig from '@/views/manager/AiModelConfig.vue'
import PromptTemplate from '@/views/manager/PromptTemplate.vue'
import AnalysisQuery from '@/views/manager/AnalysisQuery.vue'
import AnalysisConversation from '@/views/manager/AnalysisConversation.vue'
import AgentPlan from '@/views/manager/AgentPlan.vue'
import AgentExecution from '@/views/manager/AgentExecution.vue'
import AnalysisReport from '@/views/manager/AnalysisReport.vue'

import FrontHome from '@/views/front/Home.vue'
import FrontPerson from '@/views/front/Person.vue'
import FrontPassword from '@/views/front/Password.vue'


const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    { path: '/', redirect: '/login' },
    {
      path: '/manager',
      component: () => import('@/views/Manager.vue'),
      children: [
        { path: 'home', meta: { name: '系统首页' }, component: () => Home,  },
        { path: 'user', meta: { name: '用户信息' }, component: () => User, },
        { path: 'dataset', meta: { name: '数据集管理' }, component: () => Dataset, },
        { path: 'datasetTable', meta: { name: '数据表管理' }, component: () => DatasetTable, },
        { path: 'datasetField', meta: { name: '字段语义管理' }, component: () => DatasetField, },
        { path: 'metricDefinition', meta: { name: '指标口径管理' }, component: () => MetricDefinition, },
        { path: 'aiModelConfig', meta: { name: 'AI模型配置' }, component: () => AiModelConfig, },
        { path: 'promptTemplate', meta: { name: 'Prompt模板管理' }, component: () => PromptTemplate, },
        { path: 'analysisConversation', meta: { name: '多轮分析会话' }, component: () => AnalysisConversation, },
        { path: 'analysisQuery', meta: { name: 'AI数据分析' }, component: () => AnalysisQuery, },
        { path: 'agentPlan', meta: { name: 'Agent分析计划' }, component: () => AgentPlan, },
        { path: 'agentExecution', meta: { name: 'Agent执行追踪' }, component: () => AgentExecution, },
        { path: 'analysisReport', meta: { name: '分析报告' }, component: () => AnalysisReport, },
        { path: 'person', meta: { name: '个人资料' }, component: () => Person, },
        { path: 'password', meta: { name: '修改密码' }, component: () => Password, },
      ]
    },
    {
      path: '/front',
      component: () => import('@/views/Front.vue'),
      children: [
        { path: 'FrontHome', component: () => FrontHome,  },
        { path: 'FrontPerson', component: () => FrontPerson,  },
        { path: 'FrontPassword', component: () => FrontPassword,  },
      ]
    },
    { path: '/login', component: () => Login },
    { path: '/register', component: () => Register },
    { path: '/404', component: () => FourOFour },
    { path: '/:pathMatch(.*)', redirect: '/404' }
  ]
})

export default router
