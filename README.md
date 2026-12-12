# Simulación de separación celular mediante filtro de placas

**Reto académico — Grupo 4**  
**Microorganismo:** *Saccharomyces cerevisiae*  
**Herramienta:** MATLAB (R2016b o posterior)

## Objetivo

Modelar la separación de células de levadura de un caldo de fermentación mediante un **filtro de placas** y estudiar el efecto de incrementar la concentración de sólidos secos de **14,5 a 30 g/L**. El ejercicio contempla filtración por lotes, una operación continua equivalente mediante filtros alternados y curvas características del proceso.

## Archivos

- [`reto_filtro_placas_unico.m`](reto_filtro_placas_unico.m): script principal con ecuaciones, simulaciones, figuras y exportación de resultados.
- `resultados_reto_filtro_placas/`: carpeta creada automáticamente al ejecutar el script (no es necesario crearla previamente).

## Ejecutar en MATLAB

1. Descarga o clona el repositorio.
2. Abre MATLAB y selecciona la carpeta que contiene `reto_filtro_placas_unico.m`.
3. Abre el script y modifica la variable `punto` al comienzo del archivo:

   ```matlab
   punto = 0;
   ```

4. Pulsa **Run** o ejecuta en la ventana de comandos:

   ```matlab
   reto_filtro_placas_unico
   ```

### Selección de apartados

| `punto` | Acción del script |
|---|---|
| `0` | Ejecuta todos los apartados y genera las comparaciones. |
| `1` | Muestra las ecuaciones y parámetros del modelo. |
| `2` | Simula la filtración por lotes con 14,5 g/L. |
| `3` | Simula la operación continua equivalente con 14,5 g/L. |
| `4` | Genera las curvas características del caso base. |
| `5` | Compara el escenario de 30 g/L con el caso base: operación alternada y curvas características. |

**Alcance del punto 5:** el enunciado exige repetir **los puntos 3 y 4** para el grupo 4. Aunque el script calcula internamente los tiempos de filtración batch —necesarios para conocer la duración de cada ciclo—, estos no constituyen un nuevo punto 2 que deba entregarse de manera independiente. La versión actual del script también imprime una comparación de tiempos batch como indicador auxiliar.

## Datos del enunciado

| Parámetro | Valor |
|---|---:|
| Volumen de caldo | 20 m³ |
| Temperatura | 30 °C |
| Presión del reactor | 1 bar |
| Diámetro celular equivalente | 6 µm |
| Densidad celular húmeda | 1075 kg/m³ |
| Densidad del sobrenadante | 1015 kg/m³ |
| Viscosidad dinámica | 1,02 mPa·s |
| Concentración inicial de sólidos secos | 14,5 g/L |
| Concentración del grupo 4 | 30 g/L |
| Fracción volumétrica de biomasa | 0,06 |
| Resistencia específica de torta de referencia | 1 × 10¹² m/kg |
| Exponente de compresibilidad | 0,67 |
| Esfericidad | 0,88 |

La única propiedad del enunciado que se modifica entre los dos casos es la **concentración celular**.

## Supuestos de diseño (editables)

El reto no proporciona parámetros suficientes para identificar un filtro comercial o definir por completo sus condiciones de operación. Se adoptan los siguientes valores **ilustrativos**:

| Variable MATLAB | Significado | Valor supuesto |
|---|---|---:|
| `p.A` | Área efectiva de filtración por filtro | 40 m² |
| `p.DeltaP` | Presión diferencial a través del filtro | 50 000 Pa (0,5 bar) |
| `p.Rm` | Resistencia del medio filtrante | 1 × 10¹⁰ m⁻¹ |
| `p.Pref` | Presión de referencia de la resistencia de torta | 100 000 Pa |
| `p.tlimpieza` | Tiempo de apertura, descarga, limpieza y cierre | 0,5 h |
| `p.nfiltros` | Número de filtros alternados | 2 |
| `p.horizonte` | Horizonte de la simulación de ciclos | 48 h |

**Nota:** la presión del reactor (1 bar) **no** es automáticamente la diferencia de presión en el filtro. El valor de 0,5 bar es un supuesto separado. El volumen recuperado se aproxima como `Vreactor*(1-phi)` = 18,8 m³ por lote; no sustituye un balance riguroso de líquido retenido en la torta.

## Modelo matemático

Se emplea una aproximación de **filtración a presión diferencial constante** con formación de torta:

\[
\alpha_{\mathrm{ef}}=\alpha_{\mathrm{ref}}\left(\frac{\Delta P}{P_{\mathrm{ref}}}\right)^s
\]

\[
t(V_f)=aV_f+bV_f^2
\]

\[
a=\frac{\mu R_m}{A\Delta P},\qquad
b=\frac{\mu\alpha_{\mathrm{ef}}c}{2A^2\Delta P}
\]

\[
q(V_f)=\frac{dV_f}{dt}=\frac{1}{a+2bV_f}
\]

Aquí `c` es la masa seca retenida por unidad de volumen de filtrado, estimada para cada escenario. La concentración de 30 g/L incrementa la masa de células por lote, la acumulación de torta y el tiempo de filtración calculado.

## ¿Qué significa «operación continua» en este modelo?

Un **filtro prensa de placas individual sigue siendo discontinuo**: filtra, se detiene, descarga la torta y se prepara para otro ciclo. El script representa **dos filtros con ciclos desfasados** y suma sus caudales instantáneos. Así se estima la capacidad media de una instalación que puede sostener el procesamiento por alternancia, pero **el caudal instantáneo no es constante**. El almacenamiento intermedio y la lógica de control no se modelan.

## Resultados y gráficas

Al ejecutar las opciones correspondientes, el programa crea la carpeta `resultados_reto_filtro_placas/` y puede generar:

- `curvas_batch.png`: cuatro curvas de filtración, con comparación cuando se ejecuta `punto = 0` o `5`.
- `operacion_alternada.png`: caudal conjunto de los filtros y volumen acumulado.
- `comparacion.csv`: tabla comparativa de los dos escenarios, para `punto = 0` o `5`.

Las curvas incluyen volumen filtrado frente a tiempo, caudal instantáneo, resistencia total y la linealización `t/V` frente a `V`.

Los valores numéricos **dependen de los supuestos de diseño** y son resultados de simulación, no datos experimentales ni especificaciones de un equipo comercial.

## Limitaciones

- Modelo simplificado de torta compresible a presión diferencial constante.
- Se supone retención completa de biomasa seca y un volumen filtrado fijo aproximado en ambos escenarios.
- Diámetro celular, densidades y esfericidad constan como datos de entrada, pero no intervienen explícitamente al estar dada la resistencia específica de la torta.
- No se modelan distribución de tamaños celulares, lavado de torta, humedad residual, ensuciamiento irreversible, consumo energético, control de válvulas ni tanques pulmón.
- No se ha validado el modelo frente a datos experimentales ni se ha verificado su ejecución en una instalación real de MATLAB.

## Créditos

Modelo y código preparados con asistencia de **ChatGPT (OpenAI)**, utilizando los datos del documento académico **«Reto: Especificación de separación en caldo de cultivo celular»**. Los parámetros de diseño adicionales se identifican como supuestos y deben justificarse en el informe.
