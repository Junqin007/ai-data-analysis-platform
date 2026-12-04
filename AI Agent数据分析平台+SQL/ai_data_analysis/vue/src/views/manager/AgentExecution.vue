<template>
  <div>
    <div class="card" style="margin-bottom: 5px">
      <el-select v-model="data.planId" filterable placeholder="请选择分析计划" style="width: 320px; margin-right: 10px" @change="handlePlanChange">
        <el-option v-for="item in data.planOptions" :key="item.id" :label="item.planTitle || item.goal" :value="item.id"></el-option>
      </el-select>
      <el-button type="primary" @click="executePlan" :loading="data.loading" :disabled="data.loading">执行计划</el-button>
    </div>
    <div class="card">
      <el-table stripe :data="data.tableData">
        <el-table-column prop="stepIndex" label="序号" width="70" />
        <el-table-column prop="stepName" label="步骤名称" min-width="150" />
        <el-table-column prop="analysisQuestion" label="分析问题" min-width="260" show-overflow-tooltip />
        <el-table-column prop="expectedSqlPurpose" label="SQL目的" min-width="220" show-overflow-tooltip />
        <el-table-column prop="chartSuggestion" label="建议图表" width="110" />
        <el-table-column prop="executionStatus" label="状态" width="100" />
        <el-table-column prop="executeTime" label="耗时(ms)" width="100" />
        <el-table-column prop="errorMessage" label="错误信息" min-width="220" show-overflow-tooltip />
      </el-table>
    </div>
  </div>
</template>

<script setup>
import {onBeforeUnmount, reactive} from "vue";
import request from "@/utils/request.js";
import {ElMessage} from "element-plus";

const data = reactive({ planId: null, planOptions: [], tableData: [], loading: false })
let pollTimer = null

const loadPlans = () => request.get('/agentPlan/selectAll', { params: { status: '已生成' } }).then(res => { if (res.code === '200') data.planOptions = res.data || [] })
const load = () => {
  if (!data.planId) {
    data.tableData = []
    return Promise.resolve([])
  }
  return request.get('/agentExecutionStep/selectAll', { params: { planId: data.planId } }).then(res => {
    if (res.code === '200') {
      data.tableData = res.data || []
      return data.tableData
    }
    return []
  })
}
const executePlan = () => {
  if (!data.planId) { ElMessage.warning('请选择分析计划'); return }
  data.loading = true
  request.post('/agentExecutionStep/executePlan/' + data.planId).then(res => {
    if (res.code === '200') {
      ElMessage.success('计划已开始执行')
      data.tableData = res.data || []
      startPolling()
    } else {
      data.loading = false
      ElMessage.error(res.msg)
    }
  }).catch(() => {
    data.loading = false
  })
}

const handlePlanChange = () => {
  stopPolling()
  data.loading = false
  load().then(() => {
    if (hasRunningStep()) {
      data.loading = true
      startPolling()
    }
  })
}

const startPolling = () => {
  stopPolling()
  pollTimer = setInterval(() => {
    load().then(() => {
      if (!hasRunningStep()) {
        data.loading = false
        stopPolling()
        if (data.tableData.some(item => item.executionStatus === '执行失败')) {
          ElMessage.warning('计划执行结束，部分步骤失败，请查看错误信息')
        } else {
          ElMessage.success('计划执行完成')
        }
      }
    })
  }, 2000)
}

const stopPolling = () => {
  if (pollTimer) {
    clearInterval(pollTimer)
    pollTimer = null
  }
}

const hasRunningStep = () => {
  return data.tableData.some(item => item.executionStatus === '待执行' || item.executionStatus === '执行中')
}

onBeforeUnmount(() => {
  stopPolling()
})

loadPlans()
</script>
