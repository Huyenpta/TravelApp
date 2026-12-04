package com.example.demo.model;

public class Place {
    private int id;
    private String name;
    private String image;
    private double rating;

    public Place(int id, String name, String image, double rating) {
        this.id = id;
        this.name = name;
        this.image = image;
        this.rating = rating;
    }

    public int getId() {
        return id;
    }

    public String getName() {
        return name;
    }

    public String getImage() {
        return image;
    }

    public double getRating() {
        return rating;
    }
}