Informe Técnico: Aplicación de Redes Neuronales Artificiales (ANN) para el Pronóstico de Series de Tiempo Financieras

1. Fundamentos del Análisis de Series de Tiempo Financieras

1.1. Introducción a las Series de Tiempo

En el ámbito financiero, una serie de tiempo representa la evolución de una variable a lo largo de intervalos cronológicos sucesivos, como el precio de cierre diario de una acción o la tasa de cambio mensual. El análisis riguroso de estas series es de una importancia estratégica fundamental, ya que permite a las organizaciones comprender patrones históricos, gestionar riesgos y, en última instancia, dar certidumbre y rumbo a la toma de decisiones de inversión y operativas.

Formalmente, una serie de tiempo se define como una colección de datos ordenados cronológicamente. Estas series pueden clasificarse en dos categorías principales:

* Series de Tiempo Univariadas: Analizan el comportamiento de una única variable a lo largo del tiempo. Un ejemplo clásico es el estudio del precio de una acción específica.
* Series de Tiempo Multivariadas: Analizan simultáneamente múltiples variables, permitiendo estudiar las interrelaciones y dependencias entre ellas, como el análisis conjunto del precio de una acción, su volumen de negociación y un índice de mercado de referencia.

El análisis y todos los modelos subsecuentes en este informe se restringirán estrictamente al enfoque univariado, utilizando únicamente los valores históricos de la propia serie como predictores.

1.2. Descomposición de una Serie de Tiempo

Para comprender el comportamiento subyacente de una serie de tiempo, es fundamental descomponerla en sus componentes constitutivos. Estos se pueden agrupar en dos categorías principales: sistemáticos, que son patrones predecibles y modelables, y no sistemáticos, que representan la aleatoriedad inherente.

* Parte Sistemática:
  * Nivel (Level): Corresponde al valor medio o base alrededor del cual fluctúa la serie. Es el componente más fundamental.
  * Tendencia (Trend): Indica la dirección general o inclinación a largo plazo de la serie, que puede ser creciente, decreciente o estable.
  * Estacionalidad (Seasonality): Se refiere a patrones cíclicos que se repiten en intervalos fijos y predecibles, como el aumento de las ventas minoristas en el último trimestre del año.
* Parte No Sistemática:
  * Ruido (Noise) o Error: Representa las fluctuaciones aleatorias e impredecibles que no pueden ser explicadas por los componentes sistemáticos. Es la variación residual que queda después de modelar la señal.

Diferentes modelos de pronóstico se especializan en capturar estos componentes de maneras distintas, lo que nos conduce a las metodologías clásicas que sirven como base para la evaluación de enfoques más avanzados.

2. Metodologías Clásicas de Pronóstico: Estableciendo un Benchmark

Antes de explorar técnicas de aprendizaje automático, es imperativo comprender y aplicar modelos de pronóstico clásicos como los de Suavizamiento Exponencial (ETS) y ARIMA. Estos modelos no solo son potentes por derecho propio, sino que también establecen un punto de referencia (benchmark) crucial. Cualquier modelo más complejo, como una red neuronal, debe demostrar su superioridad sobre estos benchmarks para justificar su implementación.

2.1. Modelos de Suavizamiento Exponencial (ETS)

La filosofía detrás de los modelos de suavizamiento exponencial es intuitiva y poderosa: las observaciones más recientes son más relevantes para predecir el futuro que las más antiguas. Por lo tanto, estos modelos asignan pesos a las observaciones pasadas que decrecen de manera exponencial a medida que retroceden en el tiempo. La familia de modelos ETS se organiza en una jerarquía de complejidad creciente, donde cada nivel añade la capacidad de modelar un componente adicional de la serie:

1. Suavizamiento Exponencial Simple (SES): Es el modelo más básico de la familia, diseñado para series que solo exhiben un Nivel, sin tendencia ni estacionalidad.
2. Modelo de Holt (Doble): Extiende el SES al incorporar un segundo parámetro para modelar tanto el Nivel como la Tendencia de la serie.
3. Modelo de Holt-Winters (Triple): Es el más completo de los tres, ya que añade un tercer parámetro para capturar Nivel, Tendencia y Estacionalidad.

En la práctica, funciones como ets(model="ZZZ") en el entorno de R proporcionan un método robusto que prueba automáticamente diferentes combinaciones de componentes (error, tendencia y estacionalidad) y selecciona la que mejor se ajusta a los datos según criterios de información como el AIC (Akaike Information Criterion).

2.2. Modelos Autorregresivos Integrados de Media Móvil (ARIMA)

El modelo ARIMA es un pilar de la econometría y el análisis de series de tiempo. Su nombre describe sus tres componentes fundamentales:

* AR (Autorregresivo): Modela la dependencia entre una observación y un número de observaciones pasadas con rezago (lags).
* I (Integrado): Utiliza la diferenciación de la serie (calcular la diferencia entre observaciones consecutivas) para hacerla estacionaria.
* MA (Media Móvil): Modela la dependencia entre una observación y el error residual de un modelo de media móvil aplicado a observaciones pasadas.

Un supuesto clave para la aplicación de modelos ARMA (la base de ARIMA) es la estacionariedad. Una serie se considera estacionaria si sus propiedades estadísticas fundamentales, como la media y la varianza, son constantes a lo largo del tiempo. Las series financieras de precios raramente son estacionarias, por lo que el proceso de modelado ARIMA requiere un paso previo de diferenciación (implementado en R con la función diff()) para estabilizarla. La estacionariedad se verifica formalmente mediante pruebas estadísticas como el test de Dickey-Fuller Aumentado (adf.test).

Una vez comprendido el funcionamiento y la aplicación de estos benchmarks, estamos en posición de explorar el enfoque de las Redes Neuronales Artificiales y evaluar su rendimiento comparativo.

3. Redes Neuronales Artificiales (ANN) para Regresión de Series de Tiempo

Las Redes Neuronales Artificiales (ANN) son un método de aprendizaje automático inspirado en la estructura y el funcionamiento del cerebro humano. Su principal fortaleza reside en la capacidad para modelar relaciones no lineales y estructuras complejas entre variables, una característica que las convierte en una herramienta potencialmente muy potente para el pronóstico financiero, donde las dinámicas del mercado a menudo escapan a las descripciones lineales.

3.1. Arquitectura de una Red Neuronal Feed-Forward

El tipo de red que se utilizará en nuestro análisis es una red feed-forward, la arquitectura más fundamental de las redes neuronales. En este modelo, la información fluye en una única dirección, hacia adelante, desde la capa de entrada hasta la capa de salida, sin ciclos ni bucles. La estructura se desglosa en las siguientes capas:

Capa	Descripción	Función Principal
Capa de Entrada (Input Layer)	Recibe los valores de las variables predictoras (datos históricos).	Alimentar la red con los datos iniciales.
Capa Oculta (Hidden Layer)	Capa intermedia de neuronas donde ocurre el "aprendizaje".	Realizar una suma ponderada de las entradas y transformarlas mediante una función de activación no lineal.
Capa de Salida (Output Layer)	Nodo final que produce el resultado.	Generar la predicción o pronóstico final.

Un componente crucial de la capa oculta son las funciones de activación (como Sigmoide o ReLU). Su propósito es introducir no linealidad en el modelo, permitiendo que la red aprenda patrones mucho más complejos que los que podría capturar un modelo de regresión lineal simple.

3.2. El Modelo Autorregresivo de Red Neuronal (NNAR)

El modelo NNAR (Neural Network AutoRegression) es la aplicación específica de una arquitectura de red neuronal feed-forward al dominio de las series de tiempo. En lugar de utilizar diferentes variables predictoras como entradas, el modelo NNAR se alimenta a sí mismo: utiliza valores históricos con rezagos de la propia serie (por ejemplo, yₜ₋₁, yₜ₋₂, yₜ₋₃) como features de entrada para predecir un valor futuro (yₜ).

La notación estándar para describir la arquitectura de estos modelos es NNAR(p, k), donde:

* p: Representa el número de rezagos o entradas históricas que se utilizan para alimentar la red.
* k: Indica el número de nodos (neuronas) en la capa oculta.

4. Ejercicio Práctico: Pronóstico de Precios de Cierre de AMZN

Esta sección detalla la aplicación práctica y la comparación rigurosa de los modelos discutidos. El objetivo es pronosticar los precios de cierre diarios de las acciones de Amazon (AMZN), evaluando el desempeño de los modelos clásicos (ARIMA, ETS) frente a los modelos NNAR para determinar el enfoque más efectivo para esta serie de datos específica.

4.1. Preparación de Datos y Metodología de Evaluación

El conjunto de datos para este ejercicio consiste en los precios de cierre diarios de las acciones de AMZN, obtenidos de Yahoo Finance para el período comprendido entre agosto de 2020 y marzo de 2021.

Para evaluar objetivamente la capacidad de pronóstico de cada modelo, los datos se dividieron siguiendo una metodología estándar:

* Conjunto de Entrenamiento (Train): 93% de los datos históricos, utilizados para ajustar los parámetros de los modelos.
* Conjunto de Prueba (Test): 7% final de los datos, reservados exclusivamente para evaluar qué tan bien los modelos pronostican valores futuros que no han visto durante el entrenamiento.

El desempeño de los pronósticos se cuantificó utilizando dos métricas estándar:

* RMSE (Raíz del Error Cuadrático Medio): Mide la desviación promedio de los pronósticos con respecto a los valores reales. Se expresa en las mismas unidades que la variable original (en este caso, dólares). Es particularmente sensible a errores grandes, ya que los penaliza cuadráticamente.
* MAPE (Error Porcentual Absoluto Medio): Mide la precisión del pronóstico como un porcentaje del valor real. Esto facilita la interpretación y la comparación de la precisión entre diferentes series, independientemente de su escala.

4.2. Modelado y Resultados de Benchmarks (ARIMA y ETS)

Para establecer una base de comparación sólida, se ajustaron y evaluaron diversos modelos clásicos. El auto.arima propuso un modelo simple ARIMA(1,1,0) como línea base, mientras que un enfoque econométrico más detallado con eacf sugirió un modelo ARIMA(7,1,3). De forma paralela, se exploraron alternativas basadas en datos de la familia de Suavizamiento Exponencial (ETS), que modelan directamente los componentes estructurales de la serie.

Al comparar el desempeño predictivo de todos los benchmarks en el conjunto de prueba, el modelo de Holt-Winters (HW) emergió como el de mejor rendimiento, superando tanto a los modelos ARIMA como a otros de la familia ETS, como Holt y SES. Este modelo, que captura nivel, tendencia y estacionalidad, se estableció como el benchmark más competitivo contra el cual se evaluarían las redes neuronales.

4.3. Modelado y Resultados con Redes Neuronales (NNAR)

A continuación, se ajustaron dos modelos de redes neuronales autorregresivas utilizando la función nnetar() en R, aplicando una transformación de Box-Cox (lambda=TRUE) para estabilizar la varianza de la serie:

1. Modelo NNAR 1 (Automático): Se permitió que la función seleccionara automáticamente los parámetros óptimos, lo que resultó en un modelo NNAR(12,6). Esto significa que la red utilizó los 12 precios de cierre anteriores para alimentar una capa oculta con 6 neuronas.
2. Modelo NNAR 2 (Manual): Basado en el análisis de autocorrelación previo (que sugirió una dependencia de 7 rezagos), se ajustó manually un modelo con p=7. La función determinó que la arquitectura óptima para esta configuración era un NNAR(7,4).

5. Análisis Comparativo y Diagnóstico de Desempeño

El objetivo de esta sección no es solo presentar una tabla de resultados, sino diagnosticar las razones subyacentes del desempeño de cada modelo. Este análisis nos permitirá extraer una lección fundamental sobre la importancia de alinear la complejidad del modelo con las características intrínsecas de los datos.

5.1. Comparación Cuantitativa de Modelos

La siguiente tabla consolida el rendimiento de pronóstico (RMSE y MAPE) de los modelos más relevantes probados en el conjunto de datos de prueba.

Modelo	RMSE	MAPE
ARIMA(7,1,3)	37.3	0.01023
holt	33.1	0.00878
HW	31.5	0.00789
nnetar_ar_7 (NNAR(7,4))	113.2	0.03244
nnetar_2 (NNAR(12,6))	101.8	0.02983

La tabla presenta los modelos clásicos de mejor desempeño junto con los resultados de las redes neuronales; benchmarks más simples como ARIMA(1,1,0) y SES mostraron tasas de error significativamente más altas y fueron excluidos para mayor claridad.

El análisis de la tabla es inequívoco: los modelos NNAR tuvieron un desempeño significativamente inferior a los modelos clásicos. Sus valores de RMSE y MAPE fueron aproximadamente tres veces mayores que los de los modelos de suavizamiento exponencial y el modelo ARIMA. El modelo de Holt-Winters (HW) emergió como el de mejor rendimiento general.

5.2. Diagnóstico de la Linealidad de la Serie

Este resultado plantea una pregunta crucial: ¿Por qué un modelo teóricamente más potente y flexible como una red neuronal fue superado de manera tan contundente por modelos mucho más simples?

La respuesta no reside en una falla de la metodología de redes neuronales, sino en las características de los datos analizados. Para investigar esto, se utilizó una herramienta de diagnóstico: el test de no linealidad (nonlinearity()), que cuantifica el grado en que una serie de tiempo se desvía de un comportamiento puramente lineal.

El resultado del test aplicado a la serie de entrenamiento de AMZN fue: 0.0835.

Un valor tan cercano a cero es un indicador claro de que la serie de precios de AMZN, durante el período de estudio, se comportó de una manera predominantemente lineal. Esta es la razón fundamental del desempeño superior de los modelos clásicos. Métodos como el Suavizamiento Exponencial de Holt-Winters y ARIMA están diseñados específicamente para capturar y proyectar estructuras lineales de nivel y tendencia. En un entorno donde no existen patrones no lineales complejos que explotar, la flexibilidad adicional de una red neuronal no solo no aporta ventajas, sino que puede introducir ruido y conducir a un peor rendimiento predictivo.

6. Conclusiones y Recomendaciones

Este informe ha detallado la aplicación y comparación de metodologías de pronóstico clásicas y de aprendizaje automático a una serie de tiempo financiera. El análisis comparativo de los modelos ARIMA, ETS y NNAR para pronosticar los precios de las acciones de Amazon arrojó hallazgos clave sobre la selección de modelos en la práctica.

Las principales conclusiones de este estudio son las siguientes:

1. No existe un modelo universalmente superior: La elección del modelo más adecuado depende críticamente de las características subyacentes de la serie de tiempo. Un modelo más complejo no es intrínsecamente mejor.
2. La complejidad no garantiza precisión: Los modelos de Redes Neuronales, a pesar de su reconocida capacidad para capturar patrones no lineales complejos, pueden tener un rendimiento inferior en series de datos que son fundamentalmente lineales. Su poder predictivo se manifiesta cuando existen tales patrones para ser aprendidos.
3. La importancia del análisis exploratorio es crucial: La ejecución de diagnósticos previos, como el test de no linealidad, es un paso fundamental en el flujo de trabajo de modelado. Estas pruebas guían la selección de una metodología apropiada y ayudan a evitar la sobre-complejidad innecesaria, ahorrando tiempo y mejorando la robustez del pronóstico final.

Basado en estos hallazgos, se emite la siguiente recomendación profesional: antes de implementar modelos complejos como las redes neuronales, es imperativo establecer benchmarks robustos con métodos clásicos (ARIMA, ETS) y realizar un análisis diagnóstico de las propiedades estadísticas de la serie. La decisión de utilizar un enfoque más avanzado debe estar justificada por la evidencia de que la serie posee características (como una fuerte no linealidad) que los modelos más simples no pueden capturar adecuadamente.
