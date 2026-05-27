<template>
  <el-card class="todo-card">
    <template #header>
      <div class="card-header">
        <span>📋 我的待办清单</span>
      </div>
    </template>

    <div class="input-row">
      <el-input
        v-model="newTitle"
        placeholder="输入新的待办事项..."
        @keyup.enter="handleAdd"
        clearable
      />
      <el-button type="primary" @click="handleAdd" :disabled="!newTitle.trim()">
        添加
      </el-button>
    </div>

    <div class="todo-list">
      <div v-if="todos.length === 0" class="empty-tip">
        暂无待办事项
      </div>
      <div
        v-for="todo in todos"
        :key="todo.id"
        class="todo-item"
      >
        <el-checkbox
          :model-value="todo.completed"
          @change="(val) => handleToggle(todo, val)"
        />
        <span :class="{ 'todo-title-done': todo.completed }" class="todo-title">
          {{ todo.title }}
        </span>
        <el-button
          type="danger"
          size="small"
          text
          @click="handleDelete(todo.id)"
        >
          删除
        </el-button>
      </div>
    </div>

    <div class="footer" v-if="todos.length > 0">
      共 {{ todos.length }} 项，已完成 {{ completedCount }} 项
    </div>
  </el-card>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue';
import { ElMessage } from 'element-plus';
import { getTodos, createTodo, updateTodo, deleteTodo } from '../api/todo';

const todos = ref([]);
const newTitle = ref('');

const completedCount = computed(() => todos.value.filter((t) => t.completed).length);

async function fetchTodos() {
  try {
    const res = await getTodos();
    todos.value = res.data;
  } catch {
    ElMessage.error('获取待办列表失败');
  }
}

async function handleAdd() {
  const title = newTitle.value.trim();
  if (!title) return;

  try {
    await createTodo(title);
    newTitle.value = '';
    await fetchTodos();
    ElMessage.success('添加成功');
  } catch {
    ElMessage.error('添加失败');
  }
}

async function handleToggle(todo, completed) {
  try {
    await updateTodo(todo.id, { completed });
    todo.completed = completed;
  } catch {
    ElMessage.error('更新失败');
  }
}

async function handleDelete(id) {
  try {
    await deleteTodo(id);
    await fetchTodos();
    ElMessage.success('删除成功');
  } catch {
    ElMessage.error('删除失败');
  }
}

onMounted(fetchTodos);
</script>

<style scoped>
.todo-card {
  margin-top: 40px;
}

.card-header {
  font-size: 20px;
  font-weight: bold;
}

.input-row {
  display: flex;
  gap: 10px;
  margin-bottom: 16px;
}

.todo-list {
  min-height: 100px;
}

.empty-tip {
  text-align: center;
  color: #999;
  padding: 40px 0;
}

.todo-item {
  display: flex;
  align-items: center;
  padding: 10px 0;
  border-bottom: 1px solid #eee;
}

.todo-title {
  flex: 1;
  margin: 0 12px;
  font-size: 15px;
}

.todo-title-done {
  text-decoration: line-through;
  color: #999;
}

.footer {
  margin-top: 16px;
  text-align: center;
  color: #666;
  font-size: 14px;
}
</style>
