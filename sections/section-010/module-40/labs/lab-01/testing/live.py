DIRECTORY = STUDENT / 'habits-141-0401'
IMAGE = 'habits-141-0401:1.0'
NAME = 'habits-141-0401'
SECRET = 's3cr3t-141-0401'

# Every FROM names the pinned tag, and the image is built on it.
if wants('pinned-base'):
    lines = [line.split() for line in read_file(DIRECTORY / 'Dockerfile').splitlines()]
    bases = [parts[1] for parts in lines if len(parts) > 1 and parts[0].upper() == 'FROM']
    assert bases and all(base == 'python:3.14.10-slim' for base in bases), f'FROM must name python:3.14.10-slim, found {bases}'
    image = inspect('image', IMAGE)
    base = inspect('image', 'python:3.14.10-slim')['RootFS']['Layers']
    assert image['RootFS']['Layers'][:len(base)] == base, f'{IMAGE} is not built on python:3.14.10-slim'

# No token in the image; the container gets it when it starts.
if wants('no-secret'):
    image = inspect('image', IMAGE)
    assert not any(item.startswith('API_TOKEN=') for item in image['Config'].get('Env') or []), f'{IMAGE} still sets API_TOKEN'
    history = docker('history', '--no-trunc', '--format', '{{.CreatedBy}}', IMAGE).stdout
    assert SECRET not in history and SECRET not in read_file(DIRECTORY / 'Dockerfile'), 'The token is still in the Dockerfile or the image history'
    container = running(NAME)
    assert container['Config']['Image'] == IMAGE, f'{NAME} does not run {IMAGE}'
    copied = docker('exec', NAME, 'sh', '-c', f'grep -rl {SECRET} /app 2>/dev/null', success=False).stdout
    assert not copied.strip(), f'The token file was copied into the image: {copied.strip()}'
    assert 'token=set' in http_get('http://127.0.0.1:8084/'), f'{NAME} does not answer on port 8084 with the token set'

# The image names a non-root user and the process runs as that user.
if wants('non-root'):
    user = (inspect('image', IMAGE)['Config'].get('User') or '').split(':')[0]
    assert user not in ('', 'root', '0'), f'{IMAGE} runs as root; set USER to a non-root user'
    running(NAME)
    uid = docker('exec', NAME, 'id', '-u').stdout.strip()
    assert uid != '0', f'{NAME} runs as root'
