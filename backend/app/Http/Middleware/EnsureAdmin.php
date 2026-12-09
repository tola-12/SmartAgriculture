<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class EnsureAdmin
{
    /**
     * Restrict access to users with the admin role.
     */
    public function handle(Request $request, Closure $next): Response
    {
        if ($request->user()?->role !== 'admin') {
            if ($request->is('api/*') || $request->expectsJson()) {
                return response()->json([
                    'status' => 'error',
                    'message' => 'អ្នកមិនមានសិទ្ធិធ្វើសកម្មភាពនេះទេ',
                ], 403);
            }

            abort(403, 'អ្នកមិនមានសិទ្ធិចូលប្រើប្រាស់ផ្នែក Admin ទេ។');
        }

        return $next($request);
    }
}
