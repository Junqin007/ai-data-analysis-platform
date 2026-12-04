<template>
  <div>
    <div class="plan-panel">
      <div class="section-title">Agent 分析计划生成</div>
      <el-form :model="data.form" label-width="112px">
        <el-form-item label="会话">
          <el-select v-model="data.form.conversationId" filterable placeholder="请选择分析会话" style="width: 100%">
            <el-option v-for="item in data.conversationOptions" :key="item.id" :label="item.title" :value="item.id"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item label="数据集">
          <el-select v-model="data.form.datasetId" filterable placeholder="请选择数据集" style="width: 100%">
            <el-option v-for="item in data.datasetOptions" :key="item.id" :label="item.name" :value="item.id"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item label="计划生成模型">
          <el-select v-model="data.form.modelConfigId" clearable filterable placeholder="不选则自动使用文本分析模型" style="width: 100%">
            <el-option v-for="item in data.modelOptions" :key="item.id" :label="item.configName + ' / ' + (item.modelPurpose || '通用模型') + ' / ' + item.modelName" :value="item.id"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item label="分析目标">
          <el-input v-model="data.form.goal" type="textarea" :rows="4" placeholder="例如：分析最近订单下降的原因，并给出后续排查方向"></el-input>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="generate" :loading="data.loading">生成计划</el-button>
        </el-form-item>
      </el-form>
      <div class="plan-result" v-if="data.result.planSteps">
        <h3>{{ data.result.planTitle }}</h3>
        <div class="step-item" v-for="(item, index) in data.planSteps" :key="index">
          <strong>{{ index + 1 }}. {{ item.stepName }}</strong>
          <p>{{ item.analysisQuestion }}</p>
          <span>{{ item.expectedSqlPurpose }}</span>
        </div>
      </div>
    </div>

    <div class="card" style="margin-top: 16px">
      <el-table stripe :data="data.tableData">
        <el-table-column prop="planTitle" label="计划标题" min-width="180" />
        <el-table-column prop="datasetName" label="数据集" min-width="160" />
        <el-table-column prop="goal" label="分析目标" min-width="260" show-overflow-tooltip />
        <el-table-column prop="status" label="状态" width="100" />
        <el-table-column prop="createTime" label="创建时间" width="170" />
        <el-table-column label="操作" width="90" fixed="right">
          <template v-slot="scope">
            <el-button type="danger" circle :icon="Delete" @click="del(scope.row.id)"></el-button>
          </template>
        </el-table-column>
      </el-table>
    </div>
  </div>
</template>

<script setup>
import {reactive} from "vue";
import request from "@/utils/request.js";
import {ElMessage, ElMessageBox} from "element-plus";
import {Delete} from "@element-plus/icons-vue";

const data = reactive({ form: {}, result: {}, planSteps: [], loading: false, tableData: [], datasetOptions: [], modelOptions: [], conversationOptions: [] })
const loadOptions = () => {
  request.get('/dataset/selectAll', { params: { status: '启用' } }).then(res => { if (res.code === '200') data.datasetOptions = res.data || [] })
  request.get('/aiModelConfig/selectAll', { params: { status: '启用' } }).then(res => { if (res.code === '200') data.modelOptions = res.data || [] })
  request.get('/analysisConversation/selectAll', { params: { status: '进行中' } }).then(res => { if (res.code === '200') data.conversationOptions = res.data || [] })
}
const load = () => request.get('/agentPlan/selectPage', { params: { pageNum: 1, pageSize: 10 } }).then(res => { if (res.code === '200') data.tableData = res.data?.list || [] })
const generate = () => {
  if (!data.form.conversationId || !data.form.datasetId || !data.form.goal) { ElMessage.warning('请选择分析会话、数据集并填写分析目标'); return }
  data.loading = true
  request.post('/agentPlan/generate', data.form).then(res => {
    if (res.code === '200') {
      ElMessage.success('生成成功')
      data.result = res.data || {}
      try { data.planSteps = JSON.parse(data.result.planSteps || '[]') } catch (e) { data.planSteps = [] }
      load()
    } else { ElMessage.error(res.msg) }
  }).finally(() => data.loading = false)
}
const del = (id) => {
  ElMessageBox.confirm('删除计划会同步删除执行步骤和分析报告，您确定删除吗？', '删除确认', { type: 'warning' }).then(() => {
    request.delete('/agentPlan/delete/' + id).then(res => {
      if (res.code === '200') {
        ElMessage.success('删除成功')
        if (data.result.id === id) {
          data.result = {}
          data.planSteps = []
        }
        load()
      } else {
        ElMessage.error(res.msg)
      }
    })
  }).catch(err => {
    console.error(err)
  })
}
loadOptions(); load()
</script>

<style scoped>
.plan-panel { background: #fff; border: 1px solid #e2e8f0; border-radius: 8px; padding: 20px; }
.section-title { font-size: 18px; font-weight: 700; margin-bottom: 18px; }
.plan-result { border-top: 1px solid #e2e8f0; margin-top: 14px; padding-top: 14px; }
.step-item { border: 1px solid #e2e8f0; border-radius: 8px; padding: 12px; margin-top: 10px; }
.step-item p { color: #334155; margin: 8px 0; }
.step-item span { color: #64748b; }
</style>
