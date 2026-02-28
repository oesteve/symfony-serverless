<?php

namespace App\Controller;

use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\Routing\Attribute\Route;

final class MainController extends AbstractController
{
    #[Route('/', name: 'app_main')]
    public function index(
        #[Autowire('%kernel.environment%')]
        string  $env,
        Request $request
    ): JsonResponse
    {
        return $this->json([
            'message' => 'Hello ' . $request->query->get('name') . "!",
            'env' => $env,
            'request_id' => $request->attributes->get('_invocation_id'),
        ]);
    }
}
