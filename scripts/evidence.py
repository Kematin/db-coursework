"""Capture actual results and plans; only the explicitly named coursework DB is used."""
import argparse
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
p = argparse.ArgumentParser()
p.add_argument('--database', default='r.agishev')
p.add_argument('--docker', action='store_true')
a = p.parse_args()
cmd = (['docker', 'compose', 'exec', '-T', 'db', 'psql', '-U', 'coursework'] if a.docker else ['psql'])
cmd += ['-X', '-v', 'ON_ERROR_STOP=1', '-d', a.database]

def run(sql):
    return subprocess.run(cmd, input=sql, text=True, capture_output=True, check=True).stdout

out = ROOT / 'docs' / 'evidence'
out.mkdir(parents=True, exist_ok=True)
(out / 'version.txt').write_text(run('SELECT version();'))
counts = run("SELECT 'account' AS relation, count(*) FROM account UNION ALL SELECT 'pet', count(*) FROM pet UNION ALL SELECT 'pet_photo', count(*) FROM pet_photo UNION ALL SELECT 'swipe', count(*) FROM swipe UNION ALL SELECT 'meeting', count(*) FROM meeting;")
(out / 'counts.txt').write_text('\n'.join(line.rstrip() for line in counts.splitlines()) + '\n')
for path in sorted((ROOT / 'queries').glob('*.sql')):
    sql = path.read_text()
    (out / (path.stem + '_result.txt')).write_text(run("SET TIME ZONE 'UTC';\n" + sql))
    explain = 'EXPLAIN (ANALYZE, BUFFERS)\n' + sql
    (out / (path.stem + '_plan.txt')).write_text(run(explain))
    # Constraints and their indexes remain: removing them would change semantics.
    before = 'BEGIN; DROP INDEX ix_pet_account, ix_swipe_pet, ix_meeting_pet, ix_pet_active_species_age;\n'
    (out / (path.stem + '_before.txt')).write_text(run(before + explain + '\nROLLBACK;'))
print('Evidence saved to', out)
