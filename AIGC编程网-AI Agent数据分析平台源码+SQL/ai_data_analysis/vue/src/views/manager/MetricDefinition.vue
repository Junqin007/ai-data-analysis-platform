<template>
  <div>
    <div class="card" style="margin-bottom: 5px">
      <el-select v-model="data.datasetId" clearable filterable placeholder="请选择数据集" style="width: 240px; margin-right: 10px" @change="load" @clear="reset">
        <el-option v-for="item in data.datasetOptions" :key="item.id" :label="item.name" :value="item.id"></el-option>
      </el-select>
      <el-input v-model="data.metricName" @clear="reset" clearable @keyup.enter="load" prefix-icon="Search" style="width: 200px; margin-right: 10px" placeholder="请输入指标名称"></el-input>
      <el-select v-model="data.metricType" clearable placeholder="指标类型" style="width: 150px; margin-right: 10px" @change="load" @clear="reset">
        <el-option label="基础指标" value="基础指标"></el-option>
        <el-option label="计算指标" value="计算指标"></el-option>
        <el-option label="比率指标" value="比率指标"></el-option>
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
        <el-table-column prop="datasetName" label="数据集" min-width="170" />
        <el-table-column prop="metricName" label="指标名称" min-width="130" />
        <el-table-column prop="metricCode" label="指标编码" min-width="140" />
        <el-table-column prop="metricType" label="指标类型" width="110" />
        <el-table-column prop="formula" label="口径公式" min-width="220" show-overflow-tooltip />
        <el-table-column prop="businessMeaning" label="业务含义" min-width="220" show-overflow-tooltip />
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

    <el-dialog title="指标口径信息" v-model="data.formVisible" width="50%" destroy-on-close>
      <el-form :model="data.form" label-width="100px" style="padding: 20px">
        <el-form-item prop="datasetId" label="所属数据集">
          <el-select v-model="data.form.datasetId" filterable placeholder="请选择数据集" style="width: 100%">
            <el-option v-for="item in data.datasetOptions" :key="item.id" :label="item.name" :value="item.id"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item prop="metricName" label="指标名称">
          <el-input v-model="data.form.metricName" placeholder="例如：销售额、客单价、复购率"></el-input>
        </el-form-item>
        <el-form-item prop="metricCode" label="指标编码">
          <el-input v-model="data.form.metricCode" placeholder="例如：sales_amount、avg_order_amount"></el-input>
        </el-form-item>
        <el-form-item prop="metricType" label="指标类型">
          <el-select v-model="data.form.metricType" placeholder="请选择指标类型" style="width: 100%">
            <el-option label="基础指标" value="基础指标"></el-option>
            <el-option label="计算指标" value="计算指标"></el-option>
            <el-option label="比率指标" value="比率指标"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item prop="formula" label="口径公式">
          <el-input v-model="data.form.formula" type="textarea" :rows="3" placeholder="请输入业务口径公式"></el-input>
        </el-form-item>
        <el-form-item prop="sqlExpression" label="SQL表达式">
          <el-input v-model="data.form.sqlExpression" type="textarea" :rows="3" placeholder="请输入可供 AI 参考的 SQL 表达式"></el-input>
        </el-form-item>
        <el-form-item prop="businessMeaning" label="业务含义">
          <el-input v-model="data.form.businessMeaning" type="textarea" :rows="4" placeholder="请输入指标含义、适用场景和限制说明"></el-input>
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
  datasetOptions: [],
  pageNum: 1,
  pageSize: 10,
  total: 0,
  datasetId: null,
  metricName: null,
  metricType: null,
  status: null,
  ids: []
})

const loadDatasets = () => {
  request.get('/dataset/selectAll', { params: { status: '启用' } }).then(res => {
    if (res.code === '200') {
      data.datasetOptions = res.data || []
    }
  })
}

const load = () => {
  request.get('/metricDefinition/selectPage', {
    params: {
      pageNum: data.pageNum,
      pageSize: data.pageSize,
      datasetId: data.datasetId,
      metricName: data.metricName,
      metricType: data.metricType,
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
  data.form = { status: '启用', sort: 1, metricType: '基础指标' }
  data.formVisible = true
}

const handleEdit = (row) => {
  data.form = JSON.parse(JSON.stringify(row))
  data.formVisible = true
}

const add = () => {
  request.post('/metricDefinition/add', data.form).then(res => {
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
  request.put('/metricDefinition/update', data.form).then(res => {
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
  if (!data.form.datasetId || !data.form.metricName || !data.form.metricCode) {
    ElMessage.warning('请选择数据集并填写指标名称和指标编码')
    return
  }
  data.form.id ? update() : add()
}

const del = (id) => {
  ElMessageBox.confirm('删除后数据无法恢复，您确定删除吗？', '删除确认', { type: 'warning' }).then(() => {
    request.delete('/metricDefinition/delete/' + id).then(res => {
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
    request.delete("/metricDefinition/delete/batch", {data: data.ids}).then(res => {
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
  data.datasetId = null
  data.metricName = null
  data.metricType = null
  data.status = null
  load()
}

loadDatasets()
load()
</script>
