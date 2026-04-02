const express = require('express');
const router = express.Router();
const {
  createTask,
  getUserTasks,
  getAllTasks,
  updateTask,
  deleteTask,
  assignTask
} = require('../controllers/taskController');

// Assuming middleware exists
const { authenticate } = require('../middleware/authMiddleware');
const { authorize } = require('../middleware/roleMiddleware');

// Create task (admin only)
router.post('/', authenticate, authorize(['admin']), createTask);

// Get user's tasks
router.get('/my', authenticate, getUserTasks);

// Get all tasks (admin only)
router.get('/', authenticate, authorize(['admin']), getAllTasks);

// Update task
router.put('/:id', authenticate, updateTask);

// Delete task (admin only)
router.delete('/:id', authenticate, authorize(['admin']), deleteTask);

// Assign task to user (admin only)
router.put('/:id/assign', authenticate, authorize(['admin']), assignTask);

module.exports = router;