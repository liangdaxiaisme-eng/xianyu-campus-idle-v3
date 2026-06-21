package com.campus.idle.service;

import com.campus.idle.dto.LoginRequest;
import com.campus.idle.dto.RegisterRequest;
import com.campus.idle.entity.User;
import com.campus.idle.repository.UserRepository;
import com.campus.idle.repository.ProductRepository;
import com.campus.idle.repository.OrderRepository;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;

@Service
public class AuthService {
    @Autowired private UserRepository userRepo;
    @Autowired private ProductRepository productRepo;
    @Autowired private OrderRepository orderRepo;
    @Autowired private PasswordEncoder passwordEncoder;
    @Value("${jwt.secret}") private String jwtSecret;
    @Value("${jwt.expiration}") private long jwtExpiration;

    public Map<String, Object> register(RegisterRequest req) {
        if (userRepo.existsByUsername(req.getUsername())) {
            Map<String, Object> r = new HashMap<>();
            r.put("code", 400); r.put("message", "用户名已存在"); r.put("data", null);
            return r;
        }
        User user = new User();
        user.setUsername(req.getUsername());
        user.setPassword(passwordEncoder.encode(req.getPassword()));
        user.setNickname(req.getNickname() != null ? req.getNickname() : req.getUsername());
        user.setPhone(req.getPhone() != null ? req.getPhone() : "");
        user.setCampus(req.getCampus() != null ? req.getCampus() : "主校区");
        userRepo.save(user);
        Map<String, Object> r = new HashMap<>();
        r.put("code", 200); r.put("message", "注册成功"); r.put("data", null);
        return r;
    }

    public Map<String, Object> login(LoginRequest req) {
        var opt = userRepo.findByUsername(req.getUsername());
        if (opt.isEmpty()) {
            Map<String, Object> r = new HashMap<>();
            r.put("code", 401); r.put("message", "用户名或密码错误"); r.put("data", null);
            return r;
        }
        User user = opt.get();
        if (!passwordEncoder.matches(req.getPassword(), user.getPassword())) {
            Map<String, Object> r = new HashMap<>();
            r.put("code", 401); r.put("message", "用户名或密码错误"); r.put("data", null);
            return r;
        }

        SecretKey key = Keys.hmacShaKeyFor(jwtSecret.getBytes(StandardCharsets.UTF_8));
        String token = Jwts.builder().subject(String.valueOf(user.getId()))
            .claim("userId", user.getId())
            .issuedAt(new Date())
            .expiration(new Date(System.currentTimeMillis() + jwtExpiration))
            .signWith(key).compact();

        Map<String, Object> userData = new HashMap<>();
        userData.put("id", user.getId());
        userData.put("username", user.getUsername());
        userData.put("nickname", user.getNickname());
        userData.put("phone", user.getPhone());
        userData.put("campus", user.getCampus());
        userData.put("avatar", user.getAvatar());
        userData.put("role", user.getRole());
        userData.put("publishedCount", productRepo.countBySellerId(user.getId()));
        userData.put("soldCount", productRepo.countBySellerIdAndStatus(user.getId(), 3));
        userData.put("boughtCount", orderRepo.countByBuyerIdAndStatus(user.getId(), 3));

        Map<String, Object> data = new HashMap<>();
        data.put("token", token);
        data.put("user", userData);

        Map<String, Object> r = new HashMap<>();
        r.put("code", 200); r.put("message", "登录成功"); r.put("data", data);
        return r;
    }
}
