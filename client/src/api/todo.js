import axios from 'axios';

const api = axios.create({
  baseURL: '/api',
});

export function getTodos() {
  return api.get('/todos');
}

export function createTodo(title) {
  return api.post('/todos', { title });
}

export function updateTodo(id, data) {
  return api.put(`/todos/${id}`, data);
}

export function deleteTodo(id) {
  return api.delete(`/todos/${id}`);
}
