package com.campus.idle.service;

import com.campus.idle.dto.ProfileRequest;
import com.campus.idle.entity.User;
import com.campus.idle.repository.UserRepository;
import com.campus.idle.repository.ProductRepository;
import com.campus.idle.repository.OrderRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.*;

@Service
public class UserService {
    @Autowired private UserRepository userRepo;
    @Autowired private ProductRepository productRepo;
    @Autowired private OrderRepository orderRepo;

    public Map<String, Object> updateProfile(Long userId, ProfileRequest req) {
        var opt = userRepo.findById(userId);
        if (opt.isEmpty()) {
            Map<String, Object> r = new HashMap<>();
            r.put("code", 404); r.put("message", "用户不存在"); r.put("data", null);
            return r;
        }
        User u = opt.get();
        if (req.getNickname() != null) u.setNickname(req.getNickname());
        if (req.getPhone() != null) u.setPhone(req.getPhone());
        if (req.getCampus() != null) u.setCampus(req.getCampus());
        userRepo.save(u);
        return toMap(u);
    }

    public Map<String, Object> getProfile(Long userId) {
        var opt = userRepo.findById(userId);
        if (opt.isEmpty()) {
            Map<String, Object> r = new HashMap<>();
            r.put("code", 404); r.put("message", "用户不存在"); r.put("data", null);
            return r;
        }
        return toMap(opt.get());
    }

    private Map<String, Object> toMap(User u) {
        Map<String, Object> m = new HashMap<>();
        m.put("id", u.getId()); m.put("username", u.getUsername());
        m.put("nickname", u.getNickname()); m.put("phone", u.getPhone());
        m.put("campus", u.getCampus()); m.put("avatar", u.getAvatar());
        m.put("role", u.getRole());
        m.put("publishedCount", productRepo.countBySellerId(u.getId()));
        m.put("soldCount", productRepo.countBySellerIdAndStatus(u.getId(), 3));
        m.put("boughtCount", orderRepo.countByBuyerIdAndStatus(u.getId(), 3));
        Map<String, Object> r = new HashMap<>();
        r.put("code", 200); r.put("data", m);
        return r;
    }
}
