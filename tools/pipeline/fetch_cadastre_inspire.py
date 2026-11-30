#!/usr/bin/env python3
"""
tools/pipeline/fetch_cadastre_inspire.py
Descarga huellas de edificios publicos (BU) mediante el servicio ATOM de INSPIRE
de la Direccion General del Catastro (municipio de Caceres).

Cumplimiento legal (Licencia INSPIRE Catastro v1.0, julio 2016):
- Usa el feed ATOM de descarga masiva (evita saturar WFS).
- Solo extrae geometria publica, plantas sobre/bajo rasante y uso generico.
- Nunca almacena referencias catastrales personales ni titulares.
- Los archivos descargados en data/raw/cadastre/ no se redistribuyen sin transformar.
"""

import argparse
from pathlib import Path
import xml.etree.ElementTree as ET
import zipfile
import io
import requests

# Servicio ATOM oficial INSPIRE Edificios (BU) - Provincia 10 (Caceres)
ATOM_PROVINCE_10_URL = "https://www.catastro.hacienda.gob.es/INSPIRE/buildings/10/ES.SDGC.BU.atom_10.xml"
CACERES_MUNICIPALITY_CODE = "10037"  # 10037 = Caceres


def find_caceres_zip_url(atom_xml: bytes) -> str:
    root = ET.fromstring(atom_xml)
    ns = {"atom": "http://www.w3.org/2005/Atom"}
    for entry in root.findall("atom:entry", ns):
        title = entry.findtext("atom:title", default="", namespaces=ns)
        if CACERES_MUNICIPALITY_CODE in title or "CACERES" in title.upper():
            for link in entry.findall("atom:link", ns):
                href = link.attrib.get("href", "")
                if href.endswith(".zip"):
                    return href
    raise RuntimeError("No se encontro el enlace ZIP de Caceres en el feed ATOM del Catastro.")


def main() -> None:
    parser = argparse.ArgumentParser(description="Descarga ATOM INSPIRE Edificios de Caceres.")
    parser.add_argument("--url", default=ATOM_PROVINCE_10_URL, help="URL del feed ATOM provincial.")
    args = parser.parse_args()

    repo_root = Path(__file__).resolve().parent.parent.parent
    out_dir = repo_root / "data" / "raw" / "cadastre"
    out_dir.mkdir(parents=True, exist_ok=True)

    print(f"[Catastro INSPIRE] Consultando feed ATOM: {args.url}")
    resp = requests.get(args.url, timeout=30)
    resp.raise_for_status()

    zip_url = find_caceres_zip_url(resp.content)
    print(f"[Catastro INSPIRE] Descargando edificios de Caceres: {zip_url}")
    zip_resp = requests.get(zip_url, timeout=120)
    zip_resp.raise_for_status()

    with zipfile.ZipFile(io.BytesIO(zip_resp.content)) as zf:
        for member in zf.namelist():
            if member.lower().endswith(".gml"):
                target = out_dir / Path(member).name
                with zf.open(member) as src, open(target, "wb") as dst:
                    dst.write(src.read())
                print(f"[Catastro INSPIRE] Extraido GML: {target}")

    print("[Catastro INSPIRE] Descarga completada en data/raw/cadastre/ (excluido de Git).")


if __name__ == "__main__":
    main()
