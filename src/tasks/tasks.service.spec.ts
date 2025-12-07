import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { NotFoundException, ForbiddenException } from '@nestjs/common';
import { TasksService } from './tasks.service';
import { Task } from './entities/task.entity';
import { CreateTaskDto } from './dto/create-task.dto';
import { UpdateTaskDto } from './dto/update-task.dto';
import { TaskStatus } from './enums/task-status.enum';

describe('TasksService', () => {
  let service: TasksService;
  let repository: Repository<Task>;

  const mockTaskRepository = {
    create: jest.fn(),
    save: jest.fn(),
    find: jest.fn(),
    findOne: jest.fn(),
    remove: jest.fn(),
  };

  const mockTask: Task = {
    id: 'task-123',
    title: 'Test Task',
    description: 'Test Description',
    status: TaskStatus.PENDING,
    userId: 'user-123',
    user: null,
    createdAt: new Date(),
    updatedAt: new Date(),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        TasksService,
        {
          provide: getRepositoryToken(Task),
          useValue: mockTaskRepository,
        },
      ],
    }).compile();

    service = module.get<TasksService>(TasksService);
    repository = module.get<Repository<Task>>(getRepositoryToken(Task));

    jest.clearAllMocks();
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });

  describe('create', () => {
    const createTaskDto: CreateTaskDto = {
      title: 'Test Task',
      description: 'Test Description',
      status: TaskStatus.PENDING,
    };

    it('should create a task successfully', async () => {
      mockTaskRepository.create.mockReturnValue(mockTask);
      mockTaskRepository.save.mockResolvedValue(mockTask);

      const result = await service.create(createTaskDto, 'user-123');

      expect(mockTaskRepository.create).toHaveBeenCalledWith({
        ...createTaskDto,
        userId: 'user-123',
      });
      expect(mockTaskRepository.save).toHaveBeenCalledWith(mockTask);
      expect(result).toEqual(mockTask);
    });
  });

  describe('findAll', () => {
    it('should return all tasks for a user', async () => {
      const tasks = [mockTask, { ...mockTask, id: 'task-456' }];
      mockTaskRepository.find.mockResolvedValue(tasks);

      const result = await service.findAll('user-123');

      expect(mockTaskRepository.find).toHaveBeenCalledWith({
        where: { userId: 'user-123' },
        order: { createdAt: 'DESC' },
      });
      expect(result).toEqual(tasks);
    });

    it('should return empty array if user has no tasks', async () => {
      mockTaskRepository.find.mockResolvedValue([]);

      const result = await service.findAll('user-123');

      expect(result).toEqual([]);
    });
  });

  describe('findOne', () => {
    it('should return a task if found and user owns it', async () => {
      mockTaskRepository.findOne.mockResolvedValue(mockTask);

      const result = await service.findOne('task-123', 'user-123');

      expect(mockTaskRepository.findOne).toHaveBeenCalledWith({
        where: { id: 'task-123' },
      });
      expect(result).toEqual(mockTask);
    });

    it('should throw NotFoundException if task not found', async () => {
      mockTaskRepository.findOne.mockResolvedValue(null);

      await expect(service.findOne('task-999', 'user-123')).rejects.toThrow(
        NotFoundException,
      );
    });

    it('should throw ForbiddenException if user does not own the task', async () => {
      const otherUserTask = { ...mockTask, userId: 'other-user' };
      mockTaskRepository.findOne.mockResolvedValue(otherUserTask);

      await expect(service.findOne('task-123', 'user-123')).rejects.toThrow(
        ForbiddenException,
      );
    });
  });

  describe('update', () => {
    const updateTaskDto: UpdateTaskDto = {
      title: 'Updated Title',
      status: TaskStatus.COMPLETED,
    };

    it('should update a task successfully', async () => {
      const updatedTask = { ...mockTask, ...updateTaskDto };
      mockTaskRepository.findOne.mockResolvedValue(mockTask);
      mockTaskRepository.save.mockResolvedValue(updatedTask);

      const result = await service.update('task-123', updateTaskDto, 'user-123');

      expect(mockTaskRepository.findOne).toHaveBeenCalledWith({
        where: { id: 'task-123' },
      });
      expect(mockTaskRepository.save).toHaveBeenCalled();
      expect(result).toEqual(updatedTask);
    });

    it('should throw NotFoundException if task not found', async () => {
      mockTaskRepository.findOne.mockResolvedValue(null);

      await expect(
        service.update('task-999', updateTaskDto, 'user-123'),
      ).rejects.toThrow(NotFoundException);
    });

    it('should throw ForbiddenException if user does not own the task', async () => {
      const otherUserTask = { ...mockTask, userId: 'other-user' };
      mockTaskRepository.findOne.mockResolvedValue(otherUserTask);

      await expect(
        service.update('task-123', updateTaskDto, 'user-123'),
      ).rejects.toThrow(ForbiddenException);
    });
  });

  describe('remove', () => {
    it('should delete a task owned by the user', async () => {
      mockTaskRepository.findOne.mockResolvedValue(mockTask);
      mockTaskRepository.remove.mockResolvedValue(mockTask);

      const result = await service.remove('task-123', 'user-123');

      expect(mockTaskRepository.findOne).toHaveBeenCalledWith({
        where: { id: 'task-123' },
      });
      expect(mockTaskRepository.remove).toHaveBeenCalledWith(mockTask);
      expect(result).toEqual({ message: 'Task deleted successfully' });
    });

    it('should throw NotFoundException if task not found', async () => {
      mockTaskRepository.findOne.mockResolvedValue(null);

      await expect(service.remove('task-999', 'user-123')).rejects.toThrow(
        NotFoundException,
      );
      expect(mockTaskRepository.remove).not.toHaveBeenCalled();
    });

    it('should throw ForbiddenException if user does not own the task', async () => {
      const otherUserTask = { ...mockTask, userId: 'other-user' };
      mockTaskRepository.findOne.mockResolvedValue(otherUserTask);

      await expect(service.remove('task-123', 'user-123')).rejects.toThrow(
        ForbiddenException,
      );
      expect(mockTaskRepository.remove).not.toHaveBeenCalled();
    });
  });
});
