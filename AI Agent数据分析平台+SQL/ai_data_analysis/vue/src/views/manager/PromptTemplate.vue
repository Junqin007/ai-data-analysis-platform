<template>
  <div>
    <div class="card" style="margin-bottom: 5px">
      <el-input v-model="data.templateName" @clear="reset" clearable @keyup.enter="load" prefix-icon="Search" style="width: 220px; margin-right: 10px" placeholder="请输入模板名称"></el-input>
      <el-select v-model="data.templateType" clearable placeholder="模板类型" style="width: 180px; margin-right: 10px" @change="load" @clear="reset">
        <el-option label="意图识别" value="意图识别"></el-option>
        <el-option label="SQL生成" value="SQL生成"></el-option>
        <el-option label="SQL纠错" value="SQL纠错"></el-option>
        <el-option label="图表推荐" value="图表推荐"></el-option>
        <el-option label="数据解读" value="数据解读"></el-option>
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
        <el-table-column prop="templateName" label="模板名称" min-width="150" />
        <el-table-column prop="templateType" label="模板类型" width="110" />
        <el-table-column prop="variables" label="变量" min-width="180" show-overflow-tooltip />
        <el-table-column prop="description" label="说明" min-width="220" show-overflow-tooltip />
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

    <el-dialog title="Prompt模板" v-model="data.formVisible" width="58%" destroy-on-close>
      <el-form :model="data.form" label-width="100px" style="padding: 20px">
        <el-form-item prop="templateName" label="模板名称">
          <el-input v-model="data.form.templateName" placeholder="请输入模板名称"></el-input>
        </el-form-item>
        <el-form-item prop="templateType" label="模板类型">
          <el-select v-model="data.form.templateType" placeholder="请选择模板类型" style="width: 100%">
            <el-option label="意图识别" value="意图识别"></el-option>
            <el-option label="SQL生成" value="SQL生成"></el-option>
            <el-option label="SQL纠错" value="SQL纠错"></el-option>
            <el-option label="图表推荐" value="图表推荐"></el-option>
            <el-option label="数据解读" value="数据解读"></el-option>
            <el-option label="报告生成" value="报告生成"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item prop="variables" label="变量">
          <el-input v-model="data.form.variables" placeholder="例如：userQuestion,datasetSchema,metricDefinitions"></el-input>
        </el-form-item>
        <el-form-item prop="content" label="模板内容">
          <el-input v-model="data.form.content" type="textarea" :rows="10" placeholder="请输入 Prompt 模板内容"></el-input>
        </el-form-item>
        <el-form-item prop="description" label="说明">
          <el-input v-model="data.form.description" type="textarea" :rows="3" placeholder="请输入模板使用说明"></el-input>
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
  templateName: null,
  templateType: null,
  status: null,
  ids: []
})

const load = () => {
  request.get('/promptTemplate/selectPage', {
    params: {
      pageNum: data.pageNum,
      pageSize: data.pageSize,
      templateName: data.templateName,
      templateType: data.templateType,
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
  data.form = { status: '启用', sort: 1 }
  data.formVisible = true
}

const handleEdit = (row) => {
  data.form = JSON.parse(JSON.stringify(row))
  data.formVisible = true
}

const add = () => {
  request.post('/promptTemplate/add', data.form).then(res => {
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
  request.put('/promptTemplate/update', data.form).then(res => {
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
  if (!data.form.templateName || !data.form.templateType || !data.form.content) {
    ElMessage.warning('请填写模板名称、模板类型和模板内容')
    return
  }
  data.form.id ? update() : add()
}

const del = (id) => {
  ElMessageBox.confirm('删除后数据无法恢复，您确定删除吗？', '删除确认', { type: 'warning' }).then(() => {
    request.delete('/promptTemplate/delete/' + id).then(res => {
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
    request.delete("/promptTemplate/delete/batch", {data: data.ids}).then(res => {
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
  data.templateName = null
  data.templateType = null
  data.status = null
  load()
}

load()
</script>
