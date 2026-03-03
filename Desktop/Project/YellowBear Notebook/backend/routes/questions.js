const express = require('express');
const router = express.Router();
const QuestionController = require('../controllers/questionController');
const authMiddleware = require('../middleware/auth');

router.use(authMiddleware);

router.get('/', QuestionController.getList);
router.get('/today', QuestionController.getTodayStatus);
router.get('/:id', QuestionController.getDetail);
router.post('/', QuestionController.create);
router.put('/:id', QuestionController.update);
router.delete('/:id', QuestionController.delete);

module.exports = router;
