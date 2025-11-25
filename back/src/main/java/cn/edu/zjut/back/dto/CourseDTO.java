package cn.edu.zjut.back.dto;

import lombok.Data;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

/**
 * 课程创建/编辑DTO
 */
@Data
public class CourseDTO {
    private Long id;
    
    @NotBlank(message = "课程名称不能为空")
    private String courseName;
    
    @NotBlank(message = "课程代码不能为空")
    private String courseCode;
    
    private String description;
    
    @NotNull(message = "最大学生数不能为空")
    private Integer maxStudents;
    
    @NotNull(message = "学分不能为空")
    private Integer credit;
    
    @NotBlank(message = "学期不能为空")
    private String semester;
}
