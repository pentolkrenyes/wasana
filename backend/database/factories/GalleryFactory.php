<?php

namespace Database\Factories;

use App\Models\Gallery;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Gallery>
 */
class GalleryFactory extends Factory
{
    public function definition(): array
    {
        return [
            'title' => '[Placeholder] '.fake()->sentence(3),
            'description' => fake()->sentence(),
            'category' => fake()->randomElement(['Akad', 'Resepsi', 'Dekorasi']),
            'image' => 'placeholder://wasana/gallery-'.fake()->unique()->numberBetween(1, 999),
            'is_active' => true,
        ];
    }
}
