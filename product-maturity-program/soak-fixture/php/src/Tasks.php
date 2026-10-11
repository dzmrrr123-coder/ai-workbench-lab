<?php
// Tasks.php - tiny task store (disposable soak fixture, no deps, no secrets).
declare(strict_types=1);

const TASK_STATUSES = ['todo', 'doing', 'done'];

function task_create_store(): array {
    return ['tasks' => [], 'nextId' => 1];
}

function task_add(array &$store, string $title): array {
    $title = trim($title);
    if ($title === '') {
        throw new InvalidArgumentException('title must be a non-empty string');
    }
    $task = ['id' => $store['nextId']++, 'title' => $title, 'status' => 'todo'];
    $store['tasks'][] = $task;
    return $task;
}

function task_list(array $store, ?string $status = null): array {
    if ($status === null) {
        return $store['tasks'];
    }
    if (!in_array($status, TASK_STATUSES, true)) {
        throw new InvalidArgumentException('unknown status: ' . $status);
    }
    return array_values(array_filter(
        $store['tasks'],
        fn($t) => $t['status'] === $status
    ));
}
