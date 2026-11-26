
<!-- README.md is generated from README.Rmd. Please edit that file -->

# Estadísticas del Instituto de Medicina Legal de Nicaragua

Este repositorio contiene datos extraídos de los reportes de los
anuarios estadísticos del Instituto de Medicina Legal de Nicaragua. Los
datos cubren 2014-2023 y se encuentran en la subcarpeta `data` en
formato `csv` y `rds`.

Los años 2014-2015 se digitaron a mano en `data/raw/raw_iml.xlsx`. Desde
2016, `script/00_extract_anuarios.R` extrae el cuadro “Peritación Médico
Legal por Circunscripciones” directamente de los PDF de los anuarios y
verifica que cada fila sume su total y que cada columna sume el total
nacional. Los valores de 2014 y 2015 se verificaron celda por celda
contra los cuadros de esos anuarios. El sitio del IML ya no está en
línea, así que los anuarios 2020-2022 se descargan de copias del
Internet Archive. La copia archivada de la página de anuarios del IML
lista anuarios hasta 2022.

No hay anuario de 2023. Ese año es la suma de los 12 boletines mensuales
del IML, que el mismo script descarga en `boletines/` y lee con el mismo
cuadro y las mismas verificaciones. Las cifras de 2023 son provisionales
porque el anuario corrige los boletines: para 2022, la suma de los
boletines coincide con el anuario en 113 de 140 celdas, los totales
nacionales por tipología difieren en 27 casos o menos, y algunas
delegaciones difieren en hasta 57 casos. La columna `fuente` identifica
el origen de cada año. Ticuantepe no aparece en los boletines de
noviembre y diciembre de 2023, ni Nandaime en uno de los meses.

En 2014 el anuario deja en blanco las celdas donde el servicio no
existía: 11 delegaciones no tenían psicología forense, y Tipitapa,
Ciudad Sandino y San Rafael del Sur envían las autopsias a Managua.
Estas celdas se registran como 0, igual que en los anuarios posteriores.
Un 0 en `lesiones psiquicas` o `peritacion tanatologica` puede
significar que la delegación no ofrece ese servicio, no que no hubo
casos.

### Delegaciones y departamentos

Las delegaciones del IML cambian con el tiempo. El Viejo se integra a
Chinandega en 2018, Diriamba y Jinotepe se reportan como Carazo desde
2020, y se abren Nandaime (2017), Ticuantepe (2019) y La Concepción
(2021). Bilwi y Puerto Cabezas son la misma delegación y la base usa
Puerto Cabezas en todos los años.

Para comparar en el tiempo, `data/raw/crosswalk_delegaciones.csv` asigna
cada delegación a su departamento y a su circunscripción del IML. La
asignación de departamentos sigue el Cuadro 2 del anuario 2014; las
delegaciones abiertas después se asignan al departamento de su
municipio. Las circunscripciones reproducen los subtotales publicados en
los anuarios 2016-2022. `data/iml_departamento.csv` suma los casos por
departamento, una serie sin cortes para 2014-2023.

Las variables en `data/iml.csv` son:

- `year`: año
- `circunscripcion`: delegación del IML
- `departamento`: departamento de la delegación
- `region_iml`: circunscripción del IML
- `tipologia`: tipología de la violencia
- `casos`: total de casos
- `fuente`: `anuario`, o `boletines` para 2023

`data/iml_departamento.csv` tiene `year`, `departamento`, `tipologia`,
`casos` y `fuente`. La figura muestra el total de peritajes por
departamento.

``` r
iml
#> # A tibble: 1,410 × 7
#>     year circunscripcion departamento     region_iml tipologia      casos fuente
#>    <dbl> <chr>           <chr>            <chr>      <chr>          <dbl> <chr> 
#>  1  2014 Acoyapa         Chontales        Central    lesiones fisi…   172 anuar…
#>  2  2014 Acoyapa         Chontales        Central    lesiones psiq…   215 anuar…
#>  3  2014 Acoyapa         Chontales        Central    violencia den…    70 anuar…
#>  4  2014 Acoyapa         Chontales        Central    violencia sex…    80 anuar…
#>  5  2014 Acoyapa         Chontales        Central    peritacion ta…    29 anuar…
#>  6  2014 Bluefields      Costa Caribe Sur Caribe Sur lesiones fisi…   409 anuar…
#>  7  2014 Bluefields      Costa Caribe Sur Caribe Sur lesiones psiq…   355 anuar…
#>  8  2014 Bluefields      Costa Caribe Sur Caribe Sur violencia den…   170 anuar…
#>  9  2014 Bluefields      Costa Caribe Sur Caribe Sur violencia sex…   165 anuar…
#> 10  2014 Bluefields      Costa Caribe Sur Caribe Sur peritacion ta…    40 anuar…
#> # ℹ 1,400 more rows
```

<img src="figs/peritajes.png" alt="" width="100%" />

## Reproducir la base

Los PDF no se guardan en el repositorio. `script/00_extract_anuarios.R`
descarga los anuarios 2016-2022 y los boletines de 2023 desde copias
fijas del Internet Archive, así que la base se puede reconstruir desde
cero. Para 2016-2019 el Internet Archive guarda dos versiones distintas
de cada anuario; el script usa la versión con la que se construyó esta
base. Los años 2014-2015 no necesitan PDF porque vienen de
`data/raw/raw_iml.xlsx`.

Se necesita R con `tidyverse`, `readxl` y `janitor` (y `hrbrthemes`,
`scales`, `ggtext`, `zoo` y `lubridate` para la figura), y `pdftotext`
de poppler (en macOS, `brew install poppler`). Desde la carpeta del
proyecto:

``` r
source("script/00_extract_anuarios.R")  # descarga los PDF y extrae los cuadros
source("script/01_cleaning.R")          # arma data/iml.csv y data/iml_departamento.csv
source("script/02_plot.R")              # genera figs/peritajes.png
```

## Comentarios y sugerencias

Para realizar comentarios o sugerencias sobre la base de datos puedes
abrir un issue en este repositorio:
<https://github.com/RRMaximiliano/iml_nicaragua/issues>
