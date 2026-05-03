# 🧠 Scratcher – Linux Privilege Escalation Smart Finder

## 🔍 Scratcher es tu navaja suiza para encontrar vectores de escalada de privilegios en Linux

Automatiza, simplifica y organiza búsquedas complejas usando `find`, permitiéndote detectar archivos ocultos, configuraciones sensibles, permisos débiles, binarios con SUID/SGID, archivos expuestos y más… todo con un solo comando.

---

## 🚀 Características principales

✔️ Búsquedas generales inteligentes  
✔️ Detección automática de archivos sensibles (configuración, logs, backups, ocultos…)  
✔️ Detector de SUID / SGID  
✔️ Búsqueda por nombre, palabra clave o extensión  
✔️ Filtrado por permisos:  
- rwx del usuario actual  
- rwx del grupo actual  
- Permisos específicos para un usuario objetivo  
✔️ Resultados con `ls -la` para análisis inmediato  
✔️ Soporte para archivos, directorios o ambos  

---

## 📦 Instalación

```bash
git clone https://github.com/TU_USUARIO/scratcher.git
cd scratcher
chmod +x scratcher.sh
```
Ejecutar ayuda:
```bash
./scratcher.sh -h
```
# 🧭 Uso
🔥 Búsqueda general (modo automático)

Analiza un directorio en busca de:

Archivos ocultos

Backups

Logs

Configs

SUID

SGID

Archivos con rwx del usuario actual
```bash
./scratcher.sh -b -d <ruta> -m <f|d|a>
```

# 🎯 Búsqueda específica
```bash
./scratcher.sh -d <ruta> -m <f|d|a> [opciones]
```

#🔧 Opciones disponibles

| Opción            | Descripción                               |   |    |    |    |       |                                           |
| ----------------- | ----------------------------------------- | - | -- | -- | -- | ----- | ----------------------------------------- |
| `-n <name>`       | Buscar por nombre exacto                  |   |    |    |    |       |                                           |
| `-k <word>`       | Buscar archivos que contengan una palabra |   |    |    |    |       |                                           |
| `-e <ext>`        | Buscar por extensión                      |   |    |    |    |       |                                           |
| `-t`              | Buscar archivos/directorios ocultos       |   |    |    |    |       |                                           |
| `--rwx-user`      | Archivos con rwx del usuario actual       |   |    |    |    |       |                                           |
| `--rwx-group`     | Archivos con rwx del grupo actual         |   |    |    |    |       |                                           |
| `--user <user>`   | Filtrar por propietario                   |   |    |    |    |       |                                           |
| `--group <group>` | Filtrar por grupo                         |   |    |    |    |       |                                           |
| `--perm <rwx>`    | Permisos                                  | r, w, x | rw | rx | wx | rwx | Permisos específicos del usuario filtrado |
| `--suid`          | Buscar archivos con bit SUID              |   |    |    |    |       |                                           |
| `--sgid`          | Buscar archivos con bit SGID              |   |    |    |    |       |                                           |


# 🧪 Ejemplos reales
Buscar archivos .conf dentro de /etc
```bash
./scratcher.sh -d /etc -m f -e conf
```
Archivos con SUID en /
```bash
./scratcher.sh -d / -m f --suid
```
Archivos pertenecientes al usuario www-data con permisos rwx
```bash
./scratcher.sh -d /var/www -m a --user www-data --perm rwx
```
Buscar archivos que contengan la palabra “password”
```bash
./scratcher.sh -d / -m f -k password
```

📌 Requisitos

Linux

Bash

find y ls (incluidos en cualquier distribución)


⚠️ Importante

Este script debe ejecutarse directamente en la máquina víctima, ya que su función es enumerar archivos, permisos y configuraciones locales que no pueden obtenerse de forma remota.

👤 Autor

hug0x-sec
🧠 Cybersecurity Researcher

⚠️ Aviso Legal

Scratcher está diseñado únicamente para auditorías autorizadas, investigación y formación.
El uso indebido de esta herramienta puede ser ilegal.
El autor no se hace responsable del uso malintencionado.
