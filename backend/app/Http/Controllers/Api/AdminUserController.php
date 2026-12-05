<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;

class AdminUserController extends Controller
{
    public function index()
    {
        $users = User::select('id', 'name', 'email', 'role', 'created_at')
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json([
            'status' => 'success',
            'data' => $users,
        ]);
    }

    public function updateRole(Request $request, string $id)
    {
        if ((int) $request->user()->id === (int) $id) {
            return response()->json([
                'status' => 'error',
                'message' => 'អ្នកមិនអាចប្តូរតួនាទីគណនីខ្លួនឯងបានទេ។',
            ], 422);
        }

        $validated = $request->validate([
            'role' => 'required|in:farmer,admin',
        ]);

        $user = User::findOrFail($id);
        $user->update(['role' => $validated['role']]);

        return response()->json([
            'status' => 'success',
            'message' => 'ផ្លាស់ប្តូរតួនាទីអ្នកប្រើប្រាស់បានជោគជ័យ',
            'data' => $user,
        ]);
    }
}
