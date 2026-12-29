<?php

namespace Tests\Unit;

use App\Support\PhoneNormalizer;
use InvalidArgumentException;
use PHPUnit\Framework\TestCase;

class PhoneNormalizerTest extends TestCase
{
    public function test_normalizes_various_indonesian_phone_formats(): void
    {
        $this->assertSame('6285869757356', PhoneNormalizer::normalize('0858 6975 7356'));
        $this->assertSame('6285869757356', PhoneNormalizer::normalize('+62 858-6975-7356'));
        $this->assertSame('6285869757356', PhoneNormalizer::normalize('6285869757356'));
        $this->assertSame('6285869757356', PhoneNormalizer::normalize('85869757356'));
        $this->assertSame('6285869757356', PhoneNormalizer::normalize('62085869757356'));
    }

    public function test_rejects_invalid_phone_numbers(): void
    {
        $this->expectException(InvalidArgumentException::class);

        PhoneNormalizer::normalize('021123456');
    }
}
