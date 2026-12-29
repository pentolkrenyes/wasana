<?php

namespace App\Services;

use App\Enums\UserRole;
use App\Models\User;
use App\Support\PhoneNormalizer;
use Carbon\CarbonInterface;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Laravel\Sanctum\PersonalAccessToken;

class AuthService
{
    /**
     * Register a new customer account with server-enforced customer role.
     *
     * @param  array{name: string, phone: string, email?: ?string, password: string}  $validated
     * @return array{user: User, token: string, token_type: string, expires_at: ?string}
     */
    public function registerCustomer(array $validated, string $deviceName = 'mobile-app'): array
    {
        return DB::transaction(function () use ($validated, $deviceName): array {
            $user = User::create([
                'name' => trim($validated['name']),
                'phone' => PhoneNormalizer::normalize($validated['phone']),
                'email' => isset($validated['email']) && trim((string) $validated['email']) !== ''
                    ? mb_strtolower(trim((string) $validated['email']))
                    : null,
                'password' => $validated['password'],
                'role' => UserRole::Customer,
            ]);

            return $this->issueTokenPayload($user, $deviceName);
        });
    }

    /**
     * Authenticate an existing user by email or normalized phone number.
     *
     * @return array{user: User, token: string, token_type: string, expires_at: ?string}|null
     */
    public function login(string $identifier, string $password, string $deviceName = 'mobile-app'): ?array
    {
        $user = $this->findByIdentifier($identifier);

        if (! $user || ! Hash::check($password, $user->password)) {
            return null;
        }

        return $this->issueTokenPayload($user, $deviceName);
    }

    public function revokeCurrentToken(User $user): void
    {
        $token = $user->currentAccessToken();

        if ($token instanceof PersonalAccessToken) {
            $token->delete();
        }
    }

    public function revokeAllTokens(User $user): void
    {
        $user->tokens()->delete();
    }

    public function changePassword(User $user, string $newPassword): void
    {
        DB::transaction(function () use ($user, $newPassword): void {
            $currentToken = $user->currentAccessToken();
            $currentTokenId = $currentToken instanceof PersonalAccessToken ? $currentToken->id : null;

            $user->forceFill([
                'password' => $newPassword,
            ])->save();

            // Revoke other active tokens so old sessions cannot remain valid after password rotation.
            $query = $user->tokens();
            if ($currentTokenId !== null) {
                $query->where('id', '!=', $currentTokenId);
            }
            $query->delete();
        });
    }

    private function findByIdentifier(string $identifier): ?User
    {
        $trimmed = trim($identifier);
        if ($trimmed === '') {
            return null;
        }

        if (str_contains($trimmed, '@') && filter_var($trimmed, FILTER_VALIDATE_EMAIL)) {
            return User::where('email', mb_strtolower($trimmed))->first();
        }

        $normalizedPhone = PhoneNormalizer::tryNormalize($trimmed);
        if ($normalizedPhone === null) {
            return null;
        }

        return User::where('phone', $normalizedPhone)->first();
    }

    /**
     * @return array{user: User, token: string, token_type: string, expires_at: ?string}
     */
    private function issueTokenPayload(User $user, string $deviceName): array
    {
        $expiresAt = $this->resolveTokenExpiration();
        $sanitizedDeviceName = mb_substr(trim($deviceName) !== '' ? trim($deviceName) : 'mobile-app', 0, 100);
        $newAccessToken = $user->createToken($sanitizedDeviceName, ['*'], $expiresAt);

        return [
            'user' => $user,
            'token' => $newAccessToken->plainTextToken,
            'token_type' => 'Bearer',
            'expires_at' => $expiresAt?->toIso8601String(),
        ];
    }

    private function resolveTokenExpiration(): ?CarbonInterface
    {
        $minutes = config('sanctum.expiration');

        if ($minutes === null || (int) $minutes <= 0) {
            return null;
        }

        return now()->addMinutes((int) $minutes);
    }
}
