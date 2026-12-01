DIRECTORY = STUDENT / 'notes-141-0301'
WEB = 'notes-141-0301-web-1'
DB = 'notes-141-0301-db-1'
OLD = 'label=com.docker.compose.project=old-141-0301'

# The port comes from WEB_PORT in .env, not from an edited compose.yaml.
if wants('env-port'):
    assert '${WEB_PORT}:80' in read_file(DIRECTORY / 'compose.yaml'), 'compose.yaml must still take the port from ${WEB_PORT}'
    assert 'WEB_PORT=8082' in read_file(DIRECTORY / '.env').splitlines(), '.env does not set WEB_PORT=8082'
    web = running(WEB)
    bindings = web['HostConfig']['PortBindings'].get('80/tcp') or []
    assert any(b.get('HostPort') == '8082' for b in bindings), f'{WEB} does not publish port 8082'
    assert 'Welcome to nginx' in http_get('http://127.0.0.1:8082/'), 'Port 8082 does not answer with the nginx page'

# The database settings come from db.env through env_file.
if wants('db-env'):
    assert 'env_file: db.env' in read_file(DIRECTORY / 'compose.yaml'), 'compose.yaml must still read db.env with env_file'
    lines = read_file(DIRECTORY / 'db.env').splitlines()
    assert 'POSTGRES_DB=notes' in lines, 'db.env does not set POSTGRES_DB=notes'
    assert any(line.startswith('POSTGRES_PASSWORD=') and len(line) > 18 for line in lines), 'db.env does not set POSTGRES_PASSWORD'
    db = running(DB)
    assert 'POSTGRES_DB=notes' in db['Config']['Env'], f'{DB} does not run with POSTGRES_DB=notes'

# The table exists in the database notes.
if wants('table-created'):
    running(DB)
    result = docker('exec', DB, 'psql', '-U', 'postgres', '-d', 'notes', '-tAc', "SELECT to_regclass('public.notes')", success=False)
    assert result.returncode == 0 and result.stdout.strip() == 'notes', 'The database notes has no table notes'

# Nothing of the old project is left.
if wants('old-removed'):
    assert not docker('ps', '-aq', '--filter', OLD).stdout.split(), 'Containers of old-141-0301 are still there'
    assert not docker('network', 'ls', '-q', '--filter', OLD).stdout.split(), 'The network of old-141-0301 is still there'
    assert not docker('volume', 'ls', '-q', '--filter', OLD).stdout.split(), 'The volume old-141-0301_old-data is still there'
