"""Small independent coverage, determinism and limit tests for ZIP delivery."""
import tempfile,zipfile,random
from pathlib import Path
from _prepare_release_assets import distribute
from _pack_suite_release import check_item_resources, collect_files, parse_ignore_files


with tempfile.TemporaryDirectory(prefix='jazz-release-items-') as temp:
    root = Path(temp)
    metadata = (Path(__file__).resolve().parents[2] / 'metadata.lua').read_text(encoding='utf-8-sig')
    ignore = parse_ignore_files(metadata)
    for path in ('tmp/output.png', '.tmp/scratch.png', 'Sounds/tmp/sample.opus', 'Icons/mag-100.png'):
        (root / path).parent.mkdir(parents=True, exist_ok=True)
        (root / path).write_bytes(b'sample')
    items = root / 'items.lua'
    items.write_text('"Mod/e6L4ECj/Sounds/tmp/sample.opus", "Mod/e6L4ECj/Icons/mag-100.png"')
    files = collect_files(root, ignore)
    assert root / 'tmp/output.png' not in files and root / '.tmp/scratch.png' not in files
    check_item_resources(root, files, 'e6L4ECj')
    for missing in ('Sounds/tmp/sample.opus', 'Icons/mag-100.png'):
        try:
            check_item_resources(root, [p for p in files if p != root / missing], 'e6L4ECj')
        except RuntimeError as exc:
            assert missing in str(exc)
        else:
            raise AssertionError('missing resource accepted: ' + missing)
print('PASS: TMP sounds, root scratch exclusion and items.lua resources')

with tempfile.TemporaryDirectory(prefix='jazz-release-parts-') as temp:
    root=Path(temp);archive=root/'package.zip'
    rng=random.Random(371)
    originals={f'jazz_assets/file-{i}.bin':rng.randbytes(1800) for i in range(9)}
    with zipfile.ZipFile(archive,'w',compression=zipfile.ZIP_DEFLATED) as z:
        for name,data in originals.items():z.writestr(name,data)
    first=distribute(archive,limit=8000,target=5000)
    assert len(first)>1
    seen={}
    for row in first:
        assert row['bytes']<8000
        with zipfile.ZipFile(root/row['artifact']) as z:
            assert z.testzip() is None
            for name in z.namelist():
                assert name not in seen
                seen[name]=z.read(name)
    assert seen==originals
    assert distribute(archive,limit=8000,target=5000)==first
    assert len(distribute(archive,limit=100000,target=5000))==1
    try:distribute(archive,limit=8000,target=1000)
    except ValueError:pass
    else:raise AssertionError('oversized entry accepted')
print('PASS: complete byte coverage, no duplicates, deterministic ZIP parts, size guards, unsplit package')
