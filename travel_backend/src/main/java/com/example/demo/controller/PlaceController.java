package com.example.demo.controller;

import com.example.demo.model.Place;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api")
@CrossOrigin(origins = "*")
public class PlaceController {

    @GetMapping("/getAllPlace")
    public List<Place> getAllPlace() {
        return List.of(
            new Place(1, "Hoi An", "hoian.jpg", 4.0),
            new Place(2, "Sai Gon", "saigon.jpg", 4.5),
            new Place(3, "Da Nang", "danang.jpg", 4.8),
            new Place(4, "Ha Long", "halong.jpg", 4.9),
            new Place(5, "Da Lat", "dalat.jpg", 4.7),
            new Place(6, "Nha Trang", "nhatrang.jpg", 4.6)
        );
    }
}