package cn.edu.zjut.back.controller;

import cn.edu.zjut.back.common.Result;
import cn.edu.zjut.back.entity.User;
import cn.edu.zjut.back.service.UserService;
import cn.edu.zjut.back.vo.UserVO;
import org.springframework.web.bind.annotation.*;

/**
 * 用户控制器
 */
@RestController
@RequestMapping("/user")
public class UserController {
    
    private final UserService userService;
    
    public UserController(UserService userService) {
        this.userService = userService;
    }
    
    /**
     * 获取当前用户信息
     * TODO: 从JWT Token中获取userId
     */
    @GetMapping("/info")
    public Result<UserVO> getUserInfo(@RequestParam Long userId) {
        return userService.getUserInfo(userId);
    }
    
    /**
     * 更新用户信息
     */
    @PutMapping("/update")
    public Result<String> updateUser(@RequestBody User user) {
        return userService.updateUser(user);
    }
}
