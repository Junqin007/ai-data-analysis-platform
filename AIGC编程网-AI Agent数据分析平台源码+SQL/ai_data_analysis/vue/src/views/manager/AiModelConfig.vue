<template>
  <div>
    <div class="card" style="margin-bottom: 5px">
      <el-input v-model="data.configName" @clear="reset" clearable @keyup.enter="load" prefix-icon="Search" style="width: 220px; margin-right: 10px" placeholder="请输入配置名称"></el-input>
      <el-select v-model="data.provider" clearable placeholder="模型服务商" style="width: 160px; margin-right: 10px" @change="load" @clear="reset">
        <el-option label="OpenAI" value="OpenAI"></el-option>
        <el-option label="通义千问" value="通义千问"></el-option>
        <el-option label="智谱AI" value="智谱AI"></el-option>
        <el-option label="DeepSeek" value="DeepSeek"></el-option>
      </el-select>
      <el-select v-model="data.modelPurpose" clearable placeholder="模型用途" style="width: 140px; margin-right: 10px" @change="load" @clear="reset">
        <el-option label="通用模型" value="通用模型"></el-option>
        <el-option label="文本分析" value="文本分析"></el-option>
        <el-option label="SQL分析" value="SQL分析"></el-option>
        <el-option label="报告生成" value="报告生成"></el-option>
      </el-select>
      <el-select v-model="data.status" clearable placeholder="状态" style="width: 120px; margin-right: 10px" @change="load" @clear="reset">
        <el-option label="启用" value="启用"></el-option>
        <el-option label="停用" value="停用"></el-option>
      </el-select>
      <el-button type="primary" plain @click="handleAdd">新增</el-button>
      <el-button type="danger" plain @click="delBatch">批量删除</el-button>
    </div>

    <div class="card" style="margin-bottom: 5px">
      <el-table stripe :data="data.tableData" @selection-change="handleSelectionChange">
        <el-table-column type="selection" width="55" />
        <el-table-column prop="configName" label="配置名称" min-width="150" />
        <el-table-column prop="provider" label="服务商" width="110" />
        <el-table-column prop="modelPurpose" label="模型用途" width="110" />
        <el-table-column prop="baseUrl" label="接口地址" min-width="220" show-overflow-tooltip />
        <el-table-column prop="modelName" label="模型名称" min-width="150" />
        <el-table-column prop="temperature" label="温度" width="80" />
        <el-table-column prop="maxTokens" label="最大Token" width="100" />
        <el-table-column prop="status" label="状态" width="90">
          <template v-slot="scope">
            <el-tag :type="scope.row.status === '启用' ? 'success' : 'info'">{{ scope.row.status }}</el-tag>
          </template>
        </el-table-column>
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

    <el-dialog title="AI模型配置" v-model="data.formVisible" width="48%" destroy-on-close>
      <el-form :model="data.form" label-width="100px" style="padding: 20px">
        <el-form-item prop="configName" label="配置名称">
          <el-input v-model="data.form.configName" placeholder="请输入配置名称"></el-input>
        </el-form-item>
        <el-form-item prop="provider" label="服务商">
          <el-select v-model="data.form.provider" placeholder="请选择模型服务商" style="width: 100%">
            <el-option label="OpenAI" value="OpenAI"></el-option>
            <el-option label="通义千问" value="通义千问"></el-option>
            <el-option label="智谱AI" value="智谱AI"></el-option>
            <el-option label="DeepSeek" value="DeepSeek"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item prop="modelPurpose" label="模型用途">
          <el-select v-model="data.form.modelPurpose" placeholder="请选择模型用途" style="width: 100%">
            <el-option label="通用模型" value="通用模型"></el-option>
            <el-option label="文本分析" value="文本分析"></el-option>
            <el-option label="SQL分析" value="SQL分析"></el-option>
            <el-option label="报告生成" value="报告生成"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item prop="baseUrl" label="接口地址">
          <el-input v-model="data.form.baseUrl" placeholder="请输入模型接口地址"></el-input>
        </el-form-item>
        <el-form-item prop="apiKey" label="API Key">
          <el-input v-model="data.form.apiKey" placeholder="请输入 API Key" show-password></el-input>
        </el-form-item>
        <el-form-item prop="modelName" label="模型名称">
          <el-input v-model="data.form.modelName" placeholder="请输入模型名称"></el-input>
        </el-form-item>
        <el-form-item prop="temperature" label="温度">
          <el-input-number v-model="data.form.temperature" :min="0" :max="2" :step="0.1"></el-input-number>
        </el-form-item>
        <el-form-item prop="maxTokens" label="最大Token">
          <el-input-number v-model="data.form.maxTokens" :min="256" :max="32000" :step="256"></el-input-number>
        </el-form-item>
        <el-form-item prop="status" label="状态">
          <el-radio-group v-model="data.form.status">
            <el-radio label="启用"></el-radio>
            <el-radio label="停用"></el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item prop="sort" label="排序">
          <el-input-number v-model="data.form.sort" :min="1" :max="999"></el-input-number>
        </el-form-item>
      </el-form>
      <template #footer>
        <span class="dialog-footer">
          <el-button @click="data.formVisible = false">取 消</el-button>
          <el-button type="primary" @click="save">确 定</el-button>
        </span>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import {reactive} from "vue";
import request from "@/utils/request.js";
import {ElMessage, ElMessageBox} from "element-plus";
import {Delete, Edit} from "@element-plus/icons-vue";

const data = reactive({
  formVisible: false,
  form: {},
  tableData: [],
  pageNum: 1,
  pageSize: 10,
  total: 0,
  configName: null,
  provider: null,
  modelPurpose: null,
  status: null,
  ids: []
})

const load = () => {
  request.get('/aiModelConfig/selectPage', {
    params: {
      pageNum: data.pageNum,
      pageSize: data.pageSize,
      configName: data.configName,
      provider: data.provider,
      modelPurpose: data.modelPurpose,
      status: data.status
    }
  }).then(res => {
    if (res.code === '200') {
      data.tableData = res.data?.list || []
      data.total = res.data?.total
    }
  })
}

const handleAdd = () => {
  data.form = { status: '启用', sort: 1, temperature: 0.2, maxTokens: 2000, modelPurpose: '通用模型' }
  data.formVisible = true
}

const handleEdit = (row) => {
  data.form = JSON.parse(JSON.stringify(row))
  data.formVisible = true
}

const add = () => {
  request.post('/aiModelConfig/add', data.form).then(res => {
    if (res.code === '200') {
      ElMessage.success('操作成功')
      data.formVisible = false
      load()
    } else {
      ElMessage.error(res.msg)
    }
  })
}

const update = () => {
  request.put('/aiModelConfig/update', data.form).then(res => {
    if (res.code === '200') {
      ElMessage.success('操作成功')
      data.formVisible = false
      load()
    } else {
      ElMessage.error(res.msg)
    }
  })
}

const save = () => {
  if (!data.form.configName || !data.form.provider || !data.form.modelName) {
    ElMessage.warning('请填写配置名称、服务商和模型名称')
    return
  }
  data.form.id ? update() : add()
}

const del = (id) => {
  ElMessageBox.confirm('删除后数据无法恢复，您确定删除吗？', '删除确认', { type: 'warning' }).then(() => {
    request.delete('/aiModelConfig/delete/' + id).then(res => {
      if (res.code === '200') {
        ElMessage.success("删除成功")
        load()
      } else {
        ElMessage.error(res.msg)
      }
    })
  }).catch(err => {
    console.error(err)
  })
}

const delBatch = () => {
  if (!data.ids.length) {
    ElMessage.warning("请选择数据")
    return
  }
  ElMessageBox.confirm('删除后数据无法恢复，您确定删除吗？', '删除确认', { type: 'warning' }).then(() => {
    request.delete("/aiModelConfig/delete/batch", {data: data.ids}).then(res => {
      if (res.code === '200') {
        ElMessage.success('操作成功')
        load()
      } else {
        ElMessage.error(res.msg)
      }
    })
  }).catch(err => {
    console.error(err)
  })
}

const handleSelectionChange = (rows) => {
  data.ids = rows.map(v => v.id)
}

const reset = () => {
  data.configName = null
  data.provider = null
  data.modelPurpose = null
  data.status = null
  load()
}

load()
</script>
