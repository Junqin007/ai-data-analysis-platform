<template>
  <div>
    <div class="card" style="margin-bottom: 5px">
      <el-select v-model="data.datasetId" clearable filterable placeholder="请选择数据集" style="width: 220px; margin-right: 10px" @change="handleDatasetSearchChange" @clear="reset">
        <el-option v-for="item in data.datasetOptions" :key="item.id" :label="item.name" :value="item.id"></el-option>
      </el-select>
      <el-select v-model="data.tableId" clearable filterable placeholder="请选择数据表" style="width: 180px; margin-right: 10px" @change="load" @clear="resetTable">
        <el-option v-for="item in data.searchTableOptions" :key="item.id" :label="item.tableName" :value="item.id"></el-option>
      </el-select>
      <el-input v-model="data.fieldName" @clear="reset" clearable @keyup.enter="load" prefix-icon="Search" style="width: 180px; margin-right: 10px" placeholder="请输入字段名"></el-input>
      <el-select v-model="data.semanticType" clearable placeholder="语义类型" style="width: 150px; margin-right: 10px" @change="load" @clear="reset">
        <el-option label="维度" value="维度"></el-option>
        <el-option label="指标" value="指标"></el-option>
        <el-option label="时间" value="时间"></el-option>
        <el-option label="标识" value="标识"></el-option>
      </el-select>
      <el-button type="primary" plain @click="handleAdd">新增</el-button>
      <el-button type="danger" plain @click="delBatch">批量删除</el-button>
    </div>

    <div class="card" style="margin-bottom: 5px">
      <el-table stripe :data="data.tableData" @selection-change="handleSelectionChange">
        <el-table-column type="selection" width="55" />
        <el-table-column prop="datasetName" label="数据集" min-width="160" />
        <el-table-column prop="tableName" label="表名" min-width="130" />
        <el-table-column prop="fieldName" label="字段名" min-width="140" />
        <el-table-column prop="fieldComment" label="字段说明" min-width="130" />
        <el-table-column prop="fieldType" label="字段类型" width="110" />
        <el-table-column prop="semanticType" label="语义类型" width="100" />
        <el-table-column prop="businessMeaning" label="业务含义" min-width="240" show-overflow-tooltip />
        <el-table-column prop="queryEnabled" label="可查询" width="80" />
        <el-table-column prop="aggregateEnabled" label="可聚合" width="80" />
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

    <el-dialog title="字段语义信息" v-model="data.formVisible" width="48%" destroy-on-close>
      <el-form :model="data.form" label-width="100px" style="padding: 20px">
        <el-form-item prop="datasetId" label="所属数据集">
          <el-select v-model="data.form.datasetId" filterable placeholder="请选择数据集" style="width: 100%" @change="handleFormDatasetChange">
            <el-option v-for="item in data.datasetOptions" :key="item.id" :label="item.name" :value="item.id"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item prop="tableId" label="所属表">
          <el-select v-model="data.form.tableId" filterable placeholder="请选择数据表" style="width: 100%">
            <el-option v-for="item in data.formTableOptions" :key="item.id" :label="item.tableName" :value="item.id"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item prop="fieldName" label="字段名">
          <el-input v-model="data.form.fieldName" placeholder="请输入数据库字段名"></el-input>
        </el-form-item>
        <el-form-item prop="fieldComment" label="字段说明">
          <el-input v-model="data.form.fieldComment" placeholder="请输入字段中文说明"></el-input>
        </el-form-item>
        <el-form-item prop="fieldType" label="字段类型">
          <el-input v-model="data.form.fieldType" placeholder="例如：varchar、decimal、datetime"></el-input>
        </el-form-item>
        <el-form-item prop="semanticType" label="语义类型">
          <el-select v-model="data.form.semanticType" placeholder="请选择语义类型" style="width: 100%">
            <el-option label="维度" value="维度"></el-option>
            <el-option label="指标" value="指标"></el-option>
            <el-option label="时间" value="时间"></el-option>
            <el-option label="标识" value="标识"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item prop="businessMeaning" label="业务含义">
          <el-input v-model="data.form.businessMeaning" type="textarea" :rows="4" placeholder="请输入字段在业务中的含义和使用限制"></el-input>
        </el-form-item>
        <el-form-item prop="queryEnabled" label="可查询">
          <el-radio-group v-model="data.form.queryEnabled">
            <el-radio label="是"></el-radio>
            <el-radio label="否"></el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item prop="aggregateEnabled" label="可聚合">
          <el-radio-group v-model="data.form.aggregateEnabled">
            <el-radio label="是"></el-radio>
            <el-radio label="否"></el-radio>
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
  searchTableOptions: [],
  formTableOptions: [],
  pageNum: 1,
  pageSize: 10,
  total: 0,
  datasetId: null,
  tableId: null,
  fieldName: null,
  semanticType: null,
  ids: []
})

const loadDatasets = () => {
  request.get('/dataset/selectAll', { params: { status: '启用' } }).then(res => {
    if (res.code === '200') {
      data.datasetOptions = res.data || []
    }
  })
}

const loadTables = (datasetId, target) => {
  request.get('/datasetTable/selectAll', { params: { datasetId, status: '启用' } }).then(res => {
    if (res.code === '200') {
      data[target] = res.data || []
    }
  })
}

const load = () => {
  request.get('/datasetField/selectPage', {
    params: {
      pageNum: data.pageNum,
      pageSize: data.pageSize,
      datasetId: data.datasetId,
      tableId: data.tableId,
      fieldName: data.fieldName,
      semanticType: data.semanticType
    }
  }).then(res => {
    if (res.code === '200') {
      data.tableData = res.data?.list || []
      data.total = res.data?.total
    }
  })
}

const handleDatasetSearchChange = () => {
  data.tableId = null
  data.searchTableOptions = []
  if (data.datasetId) {
    loadTables(data.datasetId, 'searchTableOptions')
  }
  load()
}

const resetTable = () => {
  data.tableId = null
  load()
}

const handleFormDatasetChange = () => {
  data.form.tableId = null
  data.formTableOptions = []
  if (data.form.datasetId) {
    loadTables(data.form.datasetId, 'formTableOptions')
  }
}

const handleAdd = () => {
  data.form = { queryEnabled: '是', aggregateEnabled: '否', sort: 1 }
  data.formTableOptions = []
  data.formVisible = true
}

const handleEdit = (row) => {
  data.form = JSON.parse(JSON.stringify(row))
  if (data.form.datasetId) {
    loadTables(data.form.datasetId, 'formTableOptions')
  }
  data.formVisible = true
}

const add = () => {
  request.post('/datasetField/add', data.form).then(res => {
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
  request.put('/datasetField/update', data.form).then(res => {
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
  if (!data.form.datasetId || !data.form.tableId || !data.form.fieldName) {
    ElMessage.warning('请选择数据集、数据表并填写字段名')
    return
  }
  data.form.id ? update() : add()
}

const del = (id) => {
  ElMessageBox.confirm('删除后数据无法恢复，您确定删除吗？', '删除确认', { type: 'warning' }).then(() => {
    request.delete('/datasetField/delete/' + id).then(res => {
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
    request.delete("/datasetField/delete/batch", {data: data.ids}).then(res => {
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
  data.tableId = null
  data.fieldName = null
  data.semanticType = null
  data.searchTableOptions = []
  load()
}

loadDatasets()
load()
</script>
