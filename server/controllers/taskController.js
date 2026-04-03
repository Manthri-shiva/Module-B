const Task = require('../models/Task');

// Create a new task
const createTask = async (req, res) => {
  try {
    const { title, description, assignedTo, dueDate, priority } = req.body;

    // Validation
    if (!title || !title.trim()) {
      return res.status(400).json({
        success: false,
        message: 'Title is required'
      });
    }

    if (!assignedTo) {
      return res.status(400).json({
        success: false,
        message: 'Assigned user is required'
      });
    }

    if (!dueDate) {
      return res.status(400).json({
        success: false,
        message: 'Due date is required'
      });
    }

    const createdBy = req.user.id; // Set by auth middleware

    const task = new Task({
      title: title.trim(),
      description: description?.trim() || '',
      assignedTo,
      createdBy,
      dueDate: new Date(dueDate),
      priority: priority || 'medium'
    });

    await task.save();
    await task.populate('assignedTo createdBy', 'name email');

    res.status(201).json({
      success: true,
      data: task,
      message: 'Task created successfully'
    });
  } catch (error) {
    console.error('Error creating task:', error);
    res.status(500).json({
      success: false,
      message: error.message || 'Failed to create task'
    });
  }
};

// Get tasks for the logged-in user
const getUserTasks = async (req, res) => {
  try {
    const userId = req.user.id;
    const { status, priority, sortBy } = req.query;

    // Build filter
    const filter = { assignedTo: userId };
    if (status && status !== 'all') filter.status = status;
    if (priority && priority !== 'all') filter.priority = priority;

    // Build sort
    let sort = { createdAt: -1 };
    if (sortBy === 'dueDate') sort = { dueDate: 1 };
    if (sortBy === 'priority') sort = { priority: -1 };

    const tasks = await Task.find(filter)
      .populate('assignedTo createdBy', 'name email')
      .sort(sort);

    res.json({
      success: true,
      data: tasks,
      message: 'Tasks retrieved successfully'
    });
  } catch (error) {
    console.error('Error retrieving user tasks:', error);
    res.status(500).json({
      success: false,
      message: error.message || 'Failed to retrieve tasks'
    });
  }
};

// Get all tasks (for admin)
const getAllTasks = async (req, res) => {
  try {
    const { status, priority, sortBy } = req.query;

    // Build filter
    const filter = {};
    if (status && status !== 'all') filter.status = status;
    if (priority && priority !== 'all') filter.priority = priority;

    // Build sort
    let sort = { createdAt: -1 };
    if (sortBy === 'dueDate') sort = { dueDate: 1 };
    if (sortBy === 'priority') sort = { priority: -1 };

    const tasks = await Task.find(filter)
      .populate('assignedTo createdBy', 'name email')
      .sort(sort);

    res.json({
      success: true,
      data: tasks,
      message: 'All tasks retrieved successfully'
    });
  } catch (error) {
    console.error('Error retrieving all tasks:', error);
    res.status(500).json({
      success: false,
      message: error.message || 'Failed to retrieve tasks'
    });
  }
};

// Update a task
const updateTask = async (req, res) => {
  try {
    const { id } = req.params;
    const updates = req.body;

    // Validate ID format
    if (!id.match(/^[0-9a-fA-F]{24}$/)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid task ID'
      });
    }

    // Don't allow updating certain fields
    delete updates.createdBy;
    delete updates.createdAt;

    const task = await Task.findByIdAndUpdate(
      id,
      { ...updates, updatedAt: new Date() },
      { new: true, runValidators: true }
    ).populate('assignedTo createdBy', 'name email');

    if (!task) {
      return res.status(404).json({
        success: false,
        message: 'Task not found'
      });
    }

    res.json({
      success: true,
      data: task,
      message: 'Task updated successfully'
    });
  } catch (error) {
    console.error('Error updating task:', error);
    res.status(500).json({
      success: false,
      message: error.message || 'Failed to update task'
    });
  }
};

// Delete a task
const deleteTask = async (req, res) => {
  try {
    const { id } = req.params;

    // Validate ID format
    if (!id.match(/^[0-9a-fA-F]{24}$/)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid task ID'
      });
    }

    const task = await Task.findByIdAndDelete(id);

    if (!task) {
      return res.status(404).json({
        success: false,
        message: 'Task not found'
      });
    }

    res.json({
      success: true,
      message: 'Task deleted successfully'
    });
  } catch (error) {
    console.error('Error deleting task:', error);
    res.status(500).json({
      success: false,
      message: error.message || 'Failed to delete task'
    });
  }
};

// Assign task to a different user
const assignTask = async (req, res) => {
  try {
    const { id } = req.params;
    const { assignedTo } = req.body;

    // Validate ID format
    if (!id.match(/^[0-9a-fA-F]{24}$/)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid task ID'
      });
    }

    if (!assignedTo) {
      return res.status(400).json({
        success: false,
        message: 'Assigned user is required'
      });
    }

    const task = await Task.findByIdAndUpdate(
      id,
      { assignedTo, updatedAt: new Date() },
      { new: true }
    ).populate('assignedTo createdBy', 'name email');

    if (!task) {
      return res.status(404).json({
        success: false,
        message: 'Task not found'
      });
    }

    res.json({
      success: true,
      data: task,
      message: 'Task assigned successfully'
    });
  } catch (error) {
    console.error('Error assigning task:', error);
    res.status(500).json({
      success: false,
      message: error.message || 'Failed to assign task'
    });
  }
};

module.exports = {
  createTask,
  getUserTasks,
  getAllTasks,
  updateTask,
  deleteTask,
  assignTask
};