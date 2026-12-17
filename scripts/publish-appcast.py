#!/usr/bin/env python3
"""Create the signed Sparkle feed for an existing release archive. Key stays in Keychain."""
import argparse
from pathlib import Path
import subprocess
import xml.etree.ElementTree as ET
from email.utils import formatdate

parser = argparse.ArgumentParser()
parser.add_argument('version')
parser.add_argument('--tag')
args = parser.parse_args()
version = args.version
tag = args.tag or 'v' + version
archive = Path('dist') / ('macSteam-Tweaked-' + version + '-arm64.zip')
tool = Path('macsteam-ui/.build/artifacts/sparkle/Sparkle/bin/sign_update')
signature = subprocess.check_output([str(tool), '--account', 'macsteam-tweaked', '-p', str(archive)], text=True).strip()
subprocess.run([str(tool), '--account', 'macsteam-tweaked', '--verify', str(archive), signature], check=True)
ns = 'http://www.andymatuschak.org/xml-namespaces/sparkle'
ET.register_namespace('sparkle', ns)
rss = ET.Element('rss', version='2.0')
channel = ET.SubElement(rss, 'channel')
ET.SubElement(channel, 'title').text = 'macSteam Tweaked'
ET.SubElement(channel, 'link').text = 'https://github.com/SkillzNoLogic/macsteam-tweaked'
item = ET.SubElement(channel, 'item')
ET.SubElement(item, 'title').text = 'macSteam Tweaked ' + version
ET.SubElement(item, 'pubDate').text = formatdate(usegmt=True)
ET.SubElement(item, '{' + ns + '}version').text = version
ET.SubElement(item, '{' + ns + '}shortVersionString').text = version
ET.SubElement(item, '{' + ns + '}minimumSystemVersion').text = '26.0'
ET.SubElement(item, 'description').text = 'Bridgeplay page for the free Wine-engine NotProton fork, CloudRedirect universal x86_64/arm64 fix, plus macSteam-Definitive Store, Fixes, OnlineFix Manager and launch-option integration.'
ET.SubElement(item, 'enclosure', {
    'url': 'https://github.com/SkillzNoLogic/macsteam-tweaked/releases/download/' + tag + '/' + archive.name,
    'length': str(archive.stat().st_size), 'type': 'application/octet-stream',
    '{' + ns + '}edSignature': signature,
})
ET.indent(rss)
ET.ElementTree(rss).write('appcast.xml', encoding='utf-8', xml_declaration=True)
print('Verified update signature; wrote appcast.xml')
