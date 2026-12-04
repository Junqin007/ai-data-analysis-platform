<template>
  <div>
    <div class="card" style="margin-bottom: 5px">
      <el-select v-model="data.datasetId" clearable filterable placeholder="请选择数据集" style="width: 240px; margin-right: 10px" @change="load" @clear="reset">
        <el-option v-for="item in data.datasetOptions" :key="item.id" :label="item.name" :value="item.id"></el-option>
      </el-select>
      <el-input v-model="data.tableName" @clear="reset" clearable @keyup.enter="load" prefix-icon="Search" style="width: 220px; margin-right: 10px" placeholder="请输入表名"></el-input>
      <el-select v-model="data.status" clearable placeholder="请选择状态" style="width: 150px; margin-right: 10px" @change="load" @clear="reset">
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
        <el-table-column prop="tableName" label="表名" min-width="150" />
        <el-table-column prop="tableComment" label="表说明" min-width="180" />
        <el-table-column prop="relationDescription" label="关系说明" min-width="240" show-overflow-tooltip />
        <el-table-column prop="status" label="状态" width="90">
          <template v-slot="scope">
            <el-tag :type="scope.row.status === '启用' ? 'success' : 'info'">{{ scope.row.status }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="sort" label="排序" width="80" />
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

    <el-dialog title="数据表信息" v-model="data.formVisible" width="46%" destroy-on-close>
      <el-form :model="data.form" label-width="100px" style="padding: 20px">
        <el-form-item prop="datasetId" label="所属数据集">
          <el-select v-model="data.form.datasetId" filterable placeholder="请选择数据集" style="width: 100%">
            <el-option v-for="item in data.datasetOptions" :key="item.id" :label="item.name" :value="item.id"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item prop="tableName" label="表名">
          <el-input v-model="data.form.tableName" placeholder="请输入数据库表名"></el-input>
        </el-form-item>
        <el-form-item prop="tableComment" label="表说明">
          <el-input v-model="data.form.tableComment" placeholder="请输入表中文说明"></el-input>
        </el-form-item>
        <el-form-item prop="relationDescription" label="关系说明">
          <el-input v-model="data.form.relationDescription" type="textarea" :rows="4" placeholder="请输入该表和其他表的关联关系"></el-input>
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
  tableName: null,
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
  request.get('/datasetTable/selectPage', {
    params: {
      pageNum: data.pageNum,
      pageSize: data.pageSize,
      datasetId: data.datasetId,
      tableName: data.tableName,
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
  request.post('/datasetTable/add', data.form).then(res => {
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
  request.put('/datasetTable/update', data.form).then(res => {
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
  if (!data.form.datasetId || !data.form.tableName) {
    ElMessage.warning('请选择数据集并填写表名')
    return
  }
  data.form.id ? update() : add()
}

const del = (id) => {
  ElMessageBox.confirm('删除后数据无法恢复，您确定删除吗？', '删除确认', { type: 'warning' }).then(() => {
    request.delete('/datasetTable/delete/' + id).then(res => {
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
    request.delete("/datasetTable/delete/batch", {data: data.ids}).then(res => {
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
  data.tableName = null
  data.status = null
  load()
}

loadDatasets()
load()
</script>
