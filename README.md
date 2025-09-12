# SARTTO

## Hva er SARTTO?

todo

## Hvordan bruke et mer avansert skjema?

todo

## Download og utskriving

På [Releases](https://github.com/picosmos/SARTTO/releases) finnes den nyeste versjonen. Der finnes forskjellige versjoner i form av PDF filer, se gjennom den og plukke den som passer best for deg.

Hvis du vil skrive dem ut, forsikre deg å skrive dem ut på "Actual Size" slik at systemet skalerer utskriften ikke unødvendig ned. Forsikre deg videre i forhåndsvisningen at avstander til kanten av arket passer også og utskriver klare å skrive alt ut. Kantavstandene er valgt svært små slit at man har mer plass til innholdet. Hvis skriveren klarer ikke å skrive så små avstander, bruke jo en skalert versjon eller akseptere kanskje manglende detaljer på kanten (f.eks. svingene på pilene).

## Build Process

The svg-files are created with [Inkscape](https://inkscape.org/) and in general they can simply be opened with the program and edited.

### Manual Process

All versions og the SARTTO schema are included in a single SVG files and the different Versions can be created by hiding/showing various layers. In Inkscape you can configure the visibility of layers through the _Layers_ tool window (<kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>L</kbd>) The following layers and elements should always be visible:

- `Header`
- `Tabell: Basics`
- `Footer`
- `Background`

If you show in addition one of the following layer combination, a valid output is generated. Be aware to not change the `id`-properties of these layer as this might break the [automated](#Automation) process.

- `Tabell: Kompakt`  
  generates the kompakt-versjon
- `Tabell: Detaljert`  
  generates the detaljert-version
- `Tabell: Detaljert` and `Tabell: Detaljert - Sum linjer`  
  generates the detaljert-version with sum-line overlay

To Create a PDF export in Inkscape, use the _Exporter_ tool window (<kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>E</kbd>) and export the whole document or page.

### Automation

We've created a semi-automatic helper-system using docker for reliable exporting all pdfs at once. Follow these steps to use it.

1. Make sure [docker](https://www.docker.com/) is installed.
2. Build the docker image if not done previously or you just updated the repository.
   ```bash
   docker-compose build --no-cache
   ```
   Be aware that building the docker image may take some time as it will install inkscape and some libraries needed.
3. Run the docker image.
   ```bash
   docker-compose up
   ```
4. To extract the exported PDF files from the container, run this command to copy them into _output_-directory:
   ```bash
   docker run --rm -v sartto_export:/export -v "$(pwd)/output":/output alpine sh -c "cp /export/*.pdf /output/"
   ```

#### Some notes on the git repository the docker image uses

On startup, the docker container executes a `git pull` without checking or changing the origin or branch. Since the git repository is placed in a persistent volume, you can change the origin and/or the branch the image operates on. Consider the following command as an example.

```bash
docker run --rm -v sartto_repository:/repository alpine/git -C /repository pull origin master
```