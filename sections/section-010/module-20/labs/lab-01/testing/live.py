DIRECTORY = STUDENT / 'web-141-0201'
PROJECT = 'web-141-0201'


def project():
    result = docker('compose', '--project-directory', str(DIRECTORY), 'config', '--format', 'json', success=False)
    assert result.returncode == 0, f'{DIRECTORY}/compose.yaml is missing or not valid'
    return json.loads(result.stdout)


# The Compose file describes the two services as asked.
if wants('compose-file'):
    config = project()
    assert config.get('name') == PROJECT, f'The project name is {config.get("name")}, not {PROJECT}'
    services = config.get('services', {})
    assert set(services) == {'web', 'cache'}, f'The services are {sorted(services)}, not cache and web'
    web, cache = services['web'], services['cache']
    assert web.get('image') == 'nginx:1.30.8-alpine', 'web must use nginx:1.30.8-alpine'
    assert cache.get('image') == 'redis:8.8.4-alpine', 'cache must use redis:8.8.4-alpine'
    assert 'cache' in (web.get('depends_on') or {}), 'web must depend on cache'
    ports = [(str(p.get('published')), p.get('target')) for p in web.get('ports', [])]
    assert ('8081', 80) in ports, 'web must publish port 8081 to container port 80'
    mounts = [m for m in web.get('volumes', []) if m.get('target') == '/usr/share/nginx/html']
    assert mounts and mounts[0].get('type') == 'bind' and mounts[0].get('read_only'), 'web must mount ./html read-only on /usr/share/nginx/html'
    assert mounts[0].get('source') == str(DIRECTORY / 'html'), 'web must mount the html folder of the project'
    data = [m for m in cache.get('volumes', []) if m.get('target') == '/data']
    assert data and data[0].get('type') == 'volume' and data[0].get('source') == 'cache-data', 'cache must mount the named volume cache-data on /data'

# The web container serves the page on port 8081.
if wants('web-serves'):
    web = running(f'{PROJECT}-web-1')
    assert web['Config']['Labels'].get('com.docker.compose.project') == PROJECT, f'{PROJECT}-web-1 was not started by Compose'
    assert 'Compose lab 141-0201' in http_get('http://127.0.0.1:8081/'), 'Port 8081 does not serve the html folder'

# The cache container keeps its data in the named volume.
if wants('cache-volume'):
    cache = running(f'{PROJECT}-cache-1')
    volumes = [m for m in cache['Mounts'] if m['Type'] == 'volume' and m['Destination'] == '/data']
    assert volumes and volumes[0]['Name'] == f'{PROJECT}_cache-data', f'{PROJECT}-cache-1 has no volume {PROJECT}_cache-data on /data'
