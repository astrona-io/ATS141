NETWORK = 'shop-141-0101'
API = 'api-141-0101'
CLIENT = 'client-141-0101'

# The network exists and uses the bridge driver.
if wants('network-created'):
    network = inspect('network', NETWORK)
    assert network['Driver'] == 'bridge', f'{NETWORK} uses the {network["Driver"]} driver, not bridge'

# The original api container runs and is attached to the network.
if wants('api-connected'):
    api = running(API)
    original = read_file('/etc/astrona-141-0101-api')
    assert api['Id'] == original, f'{API} was created again; connect the running container instead'
    assert NETWORK in api['NetworkSettings']['Networks'], f'{API} is not connected to {NETWORK}'

# The client runs busybox on the network.
if wants('client-on-network'):
    client = running(CLIENT)
    image = client['Config']['Image']
    assert image in ('busybox:1.37.0', 'docker.io/library/busybox:1.37.0'), f'{CLIENT} runs {image}, not busybox:1.37.0'
    assert NETWORK in client['NetworkSettings']['Networks'], f'{CLIENT} is not on {NETWORK}'

# Docker's DNS on the network resolves the api container by name.
if wants('name-resolves'):
    running(CLIENT)
    result = docker('exec', CLIENT, 'wget', '-qO-', '-T', '5', f'http://{API}', success=False)
    assert result.returncode == 0, f'{CLIENT} cannot reach http://{API}'
    assert 'Welcome to nginx' in result.stdout, f'http://{API} does not answer with the nginx page'
