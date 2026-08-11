package com.xiaohua.classapp.config;

import com.xiaohua.classapp.entity.TaskDefinition;
import com.xiaohua.classapp.mapper.TaskDefinitionMapper;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Map;
import java.util.function.Function;
import java.util.stream.Collectors;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class TaskDefinitionInitializerTest {

    @Mock
    private TaskDefinitionMapper mapper;

    @Test
    void initializesWeeklyExamAndTheThreeDailySlots() {
        when(mapper.selectList(null)).thenReturn(List.of());

        new TaskDefinitionInitializer(mapper).run();

        ArgumentCaptor<TaskDefinition> captor = ArgumentCaptor.forClass(TaskDefinition.class);
        verify(mapper, org.mockito.Mockito.times(9)).insert(captor.capture());

        Map<String, TaskDefinition> definitions = captor.getAllValues().stream()
            .collect(Collectors.toMap(TaskDefinition::getTaskType, Function.identity()));

        assertEquals(9, definitions.size());
        assertEquals(2, definitions.get("weekly_exam").getCategory());
        assertTrue(definitions.get("weekly_exam").getTaskSlot() == null);
        assertEquals("mainline", definitions.get("challenge").getTaskSlot());
        assertEquals("practice", definitions.get("poem_dictation").getTaskSlot());
        assertEquals("practice", definitions.get("wrong_question").getTaskSlot());
        assertEquals("review", definitions.get("duration").getTaskSlot());
        assertEquals("review", definitions.get("accuracy").getTaskSlot());
        assertTrue(definitions.values().stream()
            .filter(def -> !"weekly_exam".equals(def.getTaskType()))
            .allMatch(def -> def.getCategory() == 1));
    }
}
