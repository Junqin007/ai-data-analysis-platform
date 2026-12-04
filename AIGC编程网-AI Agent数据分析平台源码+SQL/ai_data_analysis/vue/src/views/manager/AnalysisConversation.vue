<template>
  <div>
    <div class="card" style="margin-bottom: 5px">
      <el-select v-model="data.datasetId" clearable filterable placeholder="请选择数据集" style="width: 220px; margin-right: 10px" @change="load" @clear="reset">
        <el-option v-for="item in data.datasetOptions" :key="item.id" :label="item.name" :value="item.id"></el-option>
      </el-select>
      <el-input v-model="data.title" clearable @clear="reset" @keyup.enter="load" prefix-icon="Search" style="width: 220px; margin-right: 10px" placeholder="请输入会话标题"></el-input>
      <el-button type="primary" plain @click="handleAdd">新增</el-button>
      <el-button type="danger" plain @click="delBatch">批量删除</el-button>
    </div>
    <div class="card" style="margin-bottom: 5px">
      <el-table stripe :data="data.tableData" @selection-change="handleSelectionChange">
        <el-table-column type="selection" width="55" />
        <el-table-column prop="title" label="会话标题" min-width="180" />
        <el-table-column prop="datasetName" label="数据集" min-width="170" />
        <el-table-column prop="goal" label="分析目标" min-width="260" show-overflow-tooltip />
        <el-table-column prop="status" label="状态" width="100" />
        <el-table-column prop="createTime" label="创建时间" width="170" />
        <el-table-column label="操作" width="100" fixed="right">
          <template v-slot="scope">
            <el-button type="primary" circle :icon="Edit" @click="handleEdit(scope.row)"></el-button>
            <el-button type="danger" circle :icon="Delete" @click="del(scope.row.id)"></el-button>
          </template>
        </el-table-column>
      </el-table>
    </div>
    <div class="card" v-if="data.total">
      <el-pagination @current-change="load" background layout="prev, pager, next" :page-size="data.pageSize" v-model:current-page="data.pageNum" :total="data.total" />
    </div>

    <el-dialog title="分析会话" v-model="data.formVisible" width="46%" destroy-on-close>
      <el-form :model="data.form" label-width="90px" style="padding: 20px">
        <el-form-item label="数据集">
          <el-select v-model="data.form.datasetId" filterable placeholder="请选择数据集" style="width: 100%">
            <el-option v-for="item in data.datasetOptions" :key="item.id" :label="item.name" :value="item.id"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item label="会话标题">
          <el-input v-model="data.form.title" placeholder="请输入会话标题"></el-input>
        </el-form-item>
        <el-form-item label="分析目标">
          <el-input v-model="data.form.goal" type="textarea" :rows="4" placeholder="请输入本轮多轮分析的目标"></el-input>
        </el-form-item>
        <el-form-item label="状态">
          <el-radio-group v-model="data.form.status">
            <el-radio label="进行中"></el-radio>
            <el-radio label="已完成"></el-radio>
          </el-radio-group>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="data.formVisible = false">取消</el-button>
        <el-button type="primary" @click="save">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import {reactive} from "vue";
import request from "@/utils/request.js";
import {ElMessage, ElMessageBox} from "element-plus";
import {Delete, Edit} from "@element-plus/icons-vue";

const data = reactive({ formVisible: false, form: {}, tableData: [], datasetOptions: [], pageNum: 1, pageSize: 10, total: 0, datasetId: null, title: null, ids: [] })

const loadDatasets = () => request.get('/dataset/selectAll', { params: { status: '启用' } }).then(res => { if (res.code === '200') data.datasetOptions = res.data || [] })
const load = () => request.get('/analysisConversation/selectPage', { params: { pageNum: data.pageNum, pageSize: data.pageSize, datasetId: data.datasetId, title: data.title } }).then(res => { if (res.code === '200') { data.tableData = res.data?.list || []; data.total = res.data?.total } })
const handleAdd = () => { data.form = { status: '进行中' }; data.formVisible = true }
const handleEdit = row => { data.form = JSON.parse(JSON.stringify(row)); data.formVisible = true }
const save = () => {
  if (!data.form.datasetId || !data.form.title) { ElMessage.warning('请选择数据集并填写会话标题'); return }
  const req = data.form.id ? request.put('/analysisConversation/update', data.form) : request.post('/analysisConversation/add', data.form)
  req.then(res => { if (res.code === '200') { ElMessage.success('操作成功'); data.formVisible = false; load() } else { ElMessage.error(res.msg) } })
}
const del = id => ElMessageBox.confirm('删除后数据无法恢复，您确定删除吗？', '删除确认', { type: 'warning' }).then(() => request.delete('/analysisConversation/delete/' + id).then(res => { if (res.code === '200') { ElMessage.success('删除成功'); load() } else { ElMessage.error(res.msg) } })).catch(err => console.error(err))
const delBatch = () => {
  if (!data.ids.length) { ElMessage.warning('请选择数据'); return }
  ElMessageBox.confirm('删除后数据无法恢复，您确定删除吗？', '删除确认', { type: 'warning' }).then(() => request.delete('/analysisConversation/delete/batch', { data: data.ids }).then(res => { if (res.code === '200') { ElMessage.success('操作成功'); load() } else { ElMessage.error(res.msg) } })).catch(err => console.error(err))
}
const handleSelectionChange = rows => data.ids = rows.map(v => v.id)
const reset = () => { data.datasetId = null; data.title = null; load() }
loadDatasets(); load()
</script>
