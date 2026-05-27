const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

// 获取所有待办
exports.getTodos = async (req, res) => {
  try {
    const todos = await prisma.todo.findMany({
      orderBy: { createdAt: 'desc' },
    });
    res.json(todos);
  } catch (error) {
    res.status(500).json({ error: '获取待办列表失败' });
  }
};

// 新增待办
exports.createTodo = async (req, res) => {
  const { title } = req.body;

  if (!title || title.trim() === '') {
    return res.status(400).json({ error: '任务内容不能为空' });
  }

  try {
    const todo = await prisma.todo.create({
      data: { title: title.trim() },
    });
    res.status(201).json(todo);
  } catch (error) {
    res.status(500).json({ error: '创建待办失败' });
  }
};

// 更新待办
exports.updateTodo = async (req, res) => {
  const { id } = req.params;
  const { title, completed } = req.body;

  const data = {};
  if (title !== undefined) data.title = title;
  if (completed !== undefined) data.completed = completed;

  try {
    const todo = await prisma.todo.update({
      where: { id: parseInt(id) },
      data,
    });
    res.json(todo);
  } catch (error) {
    if (error.code === 'P2025') {
      return res.status(404).json({ error: '待办事项不存在' });
    }
    res.status(500).json({ error: '更新待办失败' });
  }
};

// 删除待办
exports.deleteTodo = async (req, res) => {
  const { id } = req.params;

  try {
    await prisma.todo.delete({
      where: { id: parseInt(id) },
    });
    res.json({ message: '删除成功' });
  } catch (error) {
    if (error.code === 'P2025') {
      return res.status(404).json({ error: '待办事项不存在' });
    }
    res.status(500).json({ error: '删除待办失败' });
  }
};
