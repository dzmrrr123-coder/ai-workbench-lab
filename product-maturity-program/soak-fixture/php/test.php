<?php
// test.php - minimal assertions, exit 0 on green (disposable soak fixture).
declare(strict_types=1);
require __DIR__ . '/src/Tasks.php';

$fail = 0;
function check(string $name, bool $cond): void {
    global $fail;
    if ($cond) { echo "ok $name\n"; }
    else { echo "FAIL $name\n"; $fail++; }
}

$s = task_create_store();
$t = task_add($s, 'bayar listrik');
check('add id', $t['id'] === 1);
check('add status', $t['status'] === 'todo');
try { task_add($s, '   '); check('reject empty', false); }
catch (InvalidArgumentException $e) { check('reject empty', true); }
task_add($s, 'rapat');
check('list all', count(task_list($s)) === 2);
check('list filter', count(task_list($s, 'todo')) === 2);
try { task_list($s, 'bogus'); check('reject status', false); }
catch (InvalidArgumentException $e) { check('reject status', true); }

exit($fail > 0 ? 1 : 0);
