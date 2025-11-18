## Analítica Financiera: Actividad Final
## Caracterización de Series de Rendimientos: AAPL vs. IBM

# 1. Carga de librerías necesarias
library(fBasics)
library(PerformanceAnalytics)
library(xts)
library(quantmod)
library(ggplot2)
library(tseries)
library(dygraphs)
options(warn = -1)

# 2. Definición del período de análisis
start <- format(as.Date("2005-01-01"), "%Y-%m-%d")
end <- format(as.Date("2021-06-30"), "%Y-%m-%d")

# 3. Función para obtener precios y calcular rendimientos simples
rend <- function(simbolo, start, end) {
  # Obtener precios de Yahoo Finance
  datos <- getSymbols(simbolo, src = "yahoo", auto.assign = FALSE)
  # Eliminar datos faltantes
  datos <- na.omit(datos)
  # Mantener solo el precio de cierre ajustado (columna 6)
  datos <- datos[, 4]
  # Calcular rendimientos simples diarios
  rend <- periodReturn(datos, period = "daily", subset = paste(c(start, end), "::", sep = ""), type = 'arithmetic')
  # Asignar los datos al entorno global para acceso
  assign(simbolo, rend, envir = .GlobalEnv)
}

# 4. Obtención de datos para AAPL e IBM
rend("AAPL", start, end)
rend("IBM", start, end)

# 5. Gráfico de los rendimientos simples
rends_aapl_ibm <- merge.xts(AAPL, IBM)
colnames(rends_aapl_ibm) <- c("AAPL", "IBM")
dygraph(rends_aapl_ibm, main = "Rendimientos Diarios: AAPL vs. IBM (2005-2021)") %>% 
  dyAxis("y", label = "Rendimiento (%)") %>% 
  dyOptions(colors = RColorBrewer::brewer.pal(4, "Set1"))

# --- ANÁLISIS DEL ACTIVO: AAPL ---

# 6. Resumen estadístico de AAPL
print("--- Resumen Estadístico AAPL ---")
print(basicStats(AAPL))

# 7. Prueba de hipótesis para la media (t-test)
print("--- Prueba t para la media de AAPL ---")
t_test_aapl <- t.test(AAPL)
print(t_test_aapl)
# Interpretación: El p-valor es muy pequeño (cercano a cero), mucho menor que 0.05. 
# Por lo tanto, se rechaza la hipótesis nula (H0) de que la media de los rendimientos es igual a cero.
# Se concluye que la media del rendimiento de AAPL es estadísticamente diferente y mayor que cero.

# 8. Análisis del Sesgo (Skewness) de AAPL
print("--- Análisis de Sesgo de AAPL ---")
s3_aapl <- skewness(AAPL)
print(paste("Valor del Sesgo (AAPL):", s3_aapl))
T_aapl <- length(AAPL)
t3_aapl <- s3_aapl / sqrt(6 / T_aapl)
print(paste("Estadístico de prueba t para el sesgo (AAPL):", t3_aapl))
p_value_s3_aapl <- 2 * pt(abs(t3_aapl), T_aapl - 1, lower.tail = FALSE)
print(paste("P-valor para el sesgo (AAPL):", p_value_s3_aapl))
# Interpretación: El p-valor es extremadamente pequeño (cercano a cero), lo que nos lleva a rechazar la hipótesis nula de que el sesgo es cero.
# El valor del sesgo es negativo y estadísticamente significativo. Esto indica que la distribución de los rendimientos de AAPL tiene una cola izquierda más larga,
# sugiriendo una mayor probabilidad de pérdidas extremas en comparación con ganancias de magnitud similar.

# 9. Análisis de la Curtosis de AAPL
print("--- Análisis de Curtosis de AAPL ---")
s4_aapl <- kurtosis(AAPL)
print(paste("Exceso de Curtosis (AAPL):", s4_aapl))
t4_aapl <- s4_aapl / sqrt(24 / T_aapl)
print(paste("Estadístico de prueba t para la curtosis (AAPL):", t4_aapl))
p_value_s4_aapl <- 2 * (1 - pnorm(abs(t4_aapl)))
print(paste("P-valor para la curtosis (AAPL):", p_value_s4_aapl))
# Interpretación: El p-valor es cero, lo que indica que se rechaza la hipótesis nula de que el exceso de curtosis es cero.
# El valor del exceso de curtosis es positivo y muy significativo, lo que demuestra que la distribución es leptocúrtica.
# Esto significa que tiene "colas pesadas", y los eventos extremos (grandes ganancias o pérdidas) son mucho más probables de lo que una distribución normal sugeriría.

# 10. Pruebas de Normalidad para AAPL
print("--- Pruebas de Normalidad para AAPL ---")
print("Prueba de Jarque-Bera:")
print(normalTest(AAPL, method = 'jb'))
print("Prueba de Shapiro-Wilk:")
print(shapiro.test(as.vector(AAPL[1:5000])))
# Interpretación (Jarque-Bera y Shapiro-Wilk): Ambas pruebas arrojan un p-valor muy pequeño (cercano a cero).
# Esto lleva al rechazo de la hipótesis nula de que los datos siguen una distribución normal.
# Se concluye con alta confianza que los rendimientos de AAPL no son normales, lo cual es consistente con los hallazgos de sesgo y curtosis significativos.


# --- ANÁLISIS DEL ACTIVO: IBM ---

# 11. Resumen estadístico de IBM
print("--- Resumen Estadístico IBM ---")
print(basicStats(IBM))

# 12. Prueba de hipótesis para la media (t-test)
print("--- Prueba t para la media de IBM ---")
t_test_ibm <- t.test(IBM)
print(t_test_ibm)
# Interpretación: El p-valor es 0.0013, que es menor que 0.05. 
# Se rechaza la hipótesis nula (H0). La media de los rendimientos de IBM es estadísticamente diferente de cero.

# 13. Análisis del Sesgo (Skewness) de IBM
print("--- Análisis de Sesgo de IBM ---")
s3_ibm <- skewness(IBM)
print(paste("Valor del Sesgo (IBM):", s3_ibm))
T_ibm <- length(IBM)
t3_ibm <- s3_ibm / sqrt(6 / T_ibm)
print(paste("Estadístico de prueba t para el sesgo (IBM):", t3_ibm))
p_value_s3_ibm <- 2 * pt(abs(t3_ibm), T_ibm - 1, lower.tail = FALSE)
print(paste("P-valor para el sesgo (IBM):", p_value_s3_ibm))
# Interpretación: El p-valor es muy pequeño, por lo que se rechaza la H0. El sesgo es estadísticamente significativo.
# Al ser un valor negativo, indica que la distribución de rendimientos de IBM también presenta una cola izquierda más larga, con mayor probabilidad de pérdidas extremas.

# 14. Análisis de la Curtosis de IBM
print("--- Análisis de Curtosis de IBM ---")
s4_ibm <- kurtosis(IBM)
print(paste("Exceso de Curtosis (IBM):", s4_ibm))
t4_ibm <- s4_ibm / sqrt(24 / T_ibm)
print(paste("Estadístico de prueba t para la curtosis (IBM):", t4_ibm))
p_value_s4_ibm <- 2 * (1 - pnorm(abs(t4_ibm)))
print(paste("P-valor para la curtosis (IBM):", p_value_s4_ibm))
# Interpretación: El p-valor es cero. Se rechaza la H0. El exceso de curtosis es positivo y altamente significativo.
# La distribución es marcadamente leptocúrtica, indicando un riesgo de cola (eventos extremos) muy superior al de una distribución normal.

# 15. Pruebas de Normalidad para IBM
print("--- Pruebas de Normalidad para IBM ---")
print("Prueba de Jarque-Bera:")
print(normalTest(IBM, method = 'jb'))
print("Prueba de Shapiro-Wilk:")
print(shapiro.test(as.vector(IBM[1:5000])))
# Interpretación (Jarque-Bera y Shapiro-Wilk): Al igual que con AAPL, ambas pruebas muestran un p-valor cercano a cero.
# Se rechaza la hipótesis de normalidad. Los rendimientos de IBM no siguen una distribución normal.

# 16. Gráficos de Densidad Comparativos
par(mfrow = c(1, 2))
chart.Histogram(AAPL, methods = c("add.normal", "add.density"), colorset = c("gray", "blue", "red"))
legend("topright", legend = c("Hist-AAPL", "AAPL dist", "dnorm AAPL"), col = c("gray", "blue", "red"), lty = 1, cex = 0.7)
title("Distribución de Rendimientos de AAPL")

chart.Histogram(IBM, methods = c("add.normal", "add.density"), colorset = c("gray", "blue", "red"))
legend("topright", legend = c("Hist-IBM", "IBM dist", "dnorm IBM"), col = c("gray", "blue", "red"), lty = 1, cex = 0.7)
title("Distribución de Rendimientos de IBM")

# --- CONCLUSIÓN DEL ANÁLISIS COMPARATIVO ---
# Rendimiento Esperado: Ambas compañías muestran un rendimiento medio diario positivo y estadísticamente significativo durante el período analizado, aunque el de AAPL es notablemente mayor.
# Normalidad: Ninguna de las dos series sigue una distribución normal. Ambas son leptocúrticas (alto riesgo de cola) y presentan sesgo negativo (mayor probabilidad de pérdidas extremas).
# Riesgo (Volatilidad y Colas): AAPL presenta una mayor volatilidad (desviación estándar más alta) y un exceso de curtosis más pronunciado que IBM. Esto significa que, si bien AAPL ha ofrecido mayores rendimientos promedio, también ha sido un activo más riesgoso, con fluctuaciones más amplias y una mayor probabilidad de eventos extremos (tanto positivos como negativos) en comparación con IBM.
# El sesgo negativo en ambos casos es un punto crucial para un inversor averso al riesgo, pero es más pronunciado en IBM, lo que sugiere una asimetría hacia pérdidas extremas ligeramente mayor en proporción a su volatilidad general.
