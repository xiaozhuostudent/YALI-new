package cn.edu.zjut.back.service;

import cn.edu.zjut.back.common.Result;
import cn.edu.zjut.back.common.ResultCode;
import cn.edu.zjut.back.dto.LoginDTO;
import cn.edu.zjut.back.dto.RegisterDTO;
import cn.edu.zjut.back.entity.User;
import cn.edu.zjut.back.mapper.UserMapper;
import cn.edu.zjut.back.utils.JwtUtil;
import cn.edu.zjut.back.vo.LoginVO;
import cn.edu.zjut.back.vo.UserVO;
import org.springframework.beans.BeanUtils;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * 用户服务
 */
@Service
public class UserService {
    
    private final UserMapper userMapper;
    private final PasswordEncoder passwordEncoder;
    private final JwtUtil jwtUtil;
    
    public UserService(UserMapper userMapper, PasswordEncoder passwordEncoder, JwtUtil jwtUtil) {
        this.userMapper = userMapper;
        this.passwordEncoder = passwordEncoder;
        this.jwtUtil = jwtUtil;
    }
    
    /**
     * 用户登录
     */
    public Result<LoginVO> login(LoginDTO loginDTO) {
        User user = userMapper.findByUsername(loginDTO.getUsername());
        if (user == null) {
            return Result.error(ResultCode.USER_NOT_FOUND);
        }
        
        if (!passwordEncoder.matches(loginDTO.getPassword(), user.getPassword())) {
            return Result.error(ResultCode.PASSWORD_ERROR);
        }
        
        if (user.getStatus() == 0) {
            return Result.error("账号已被禁用");
        }
        
        // 生成Token
        String token = jwtUtil.generateToken(user.getId(), user.getUsername(), user.getRole());
        
        // 构建UserVO
        UserVO userVO = new UserVO();
        BeanUtils.copyProperties(user, userVO);
        
        LoginVO loginVO = new LoginVO(token, userVO);
        return Result.success(loginVO);
    }
    
    /**
     * 用户注册
     */
    public Result<String> register(RegisterDTO registerDTO) {
        User existUser = userMapper.findByUsername(registerDTO.getUsername());
        if (existUser != null) {
            return Result.error(ResultCode.USER_EXIST);
        }
        
        User user = new User();
        BeanUtils.copyProperties(registerDTO, user);
        user.setPassword(passwordEncoder.encode(registerDTO.getPassword()));
        user.setStatus(1);
        
        userMapper.insert(user);
        return Result.success("注册成功");
    }
    
    /**
     * 获取用户信息
     */
    public Result<UserVO> getUserInfo(Long userId) {
        User user = userMapper.findById(userId);
        if (user == null) {
            return Result.error(ResultCode.USER_NOT_FOUND);
        }
        
        UserVO userVO = new UserVO();
        BeanUtils.copyProperties(user, userVO);
        return Result.success(userVO);
    }
    
    /**
     * 更新用户信息
     */
    public Result<String> updateUser(User user) {
        userMapper.update(user);
        return Result.success("更新成功");
    }
    
    /**
     * 获取所有用户(管理员)
     */
    public Result<List<User>> getAllUsers() {
        List<User> users = userMapper.findAll();
        return Result.success(users);
    }
    
    /**
     * 删除用户(管理员)
     */
    public Result<String> deleteUser(Long userId) {
        userMapper.delete(userId);
        return Result.success("删除成功");
    }
    
    /**
     * 重置密码(管理员)
     */
    public Result<String> resetPassword(Long userId, String newPassword) {
        String encodedPassword = passwordEncoder.encode(newPassword);
        userMapper.updatePassword(userId, encodedPassword);
        return Result.success("密码重置成功");
    }
}
