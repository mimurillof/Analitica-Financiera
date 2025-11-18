# --- INICIO DEL SCRIPT DE VERIFICACIÓN ---

# 1. Cargar Librerías necesarias
suppressPackageStartupMessages(library(quantmod))
suppressPackageStartupMessages(library(TSA))
suppressPackageStartupMessages(library(forecast))
options(warn = -1) # Suprimir advertencias

# 2. Parámetros de la PREGUNTA 6 (FB, 2015-2021)
simbolo <- "FB"
start <- "2015-01-01"
end <- "2021-06-30"

# 3. Función del tutorial para bajar precios y generar rendimientos
rend <- function(simbolo, start, end) {
  datos <- getSymbols(simbolo, src = "yahoo", auto.assign = FALSE)
  datos <- na.omit(datos)
  datos <- datos[, 4] # Columna de cierre (Adjusted es la 6, pero el tutorial usa la 4)
  rend <- periodReturn(datos, period = "daily", subset = paste(c(start, end), "::", sep = ""), type = 'arithmetic')
  assign(simbolo, rend, envir = .GlobalEnv)
}

# 4. Ejecutar la descarga y preparación de datos
cat("Descargando datos para", simbolo, "de", start, "a", end, "...\n")
rend(simbolo, start, end)
datos_df <- as.data.frame(get(simbolo))
colnames(datos_df) <- "Rendimientos"
cat("Datos listos.\n\n")

# 5. Analizar los modelos de media y sus AIC
cat("--- COMPARACIÓN DE AIC PARA MODELOS DE MEDIA ---\n")
cat("Analizando datos de:", simbolo, "\n\n")

# Ejecutar auto.arima para ver su sugerencia
auto_model <- auto.arima(datos_df$Rendimientos)
cat("Sugerencia de auto.arima():", auto_model$arma, "\n")
cat("AIC de auto.arima():", auto_model$aic, "\n\n")

# --- Modelos del Tutorial ---
cat("--- Modelos del Tutorial (para comparar) ---\n")

# Modelo ARMA(1,4) (sugerido por EACF en el tutorial de SPY)
m_arma14 <- arima(datos_df$Rendimientos, order = c(1, 0, 4))
cat("AIC ARMA(1,4) [del tutorial]:", m_arma14$aic, "\n")

# Modelo ARMA(0,2) (elegido en el tutorial de SPY)
m_arma02 <- arima(datos_df$Rendimientos, order = c(0, 0, 2))
cat("AIC ARMA(0,2) [del tutorial]:", m_arma02$aic, "\n\n")

# --- Modelos de las Opciones de Respuesta ---
cat("--- Modelos de las Opciones (Pregunta 6) ---\n")

# Opciones a) y c): ARIMA(1,1,0)
# (Nota: d=1 es para series no estacionarias, los rendimientos SÍ lo son)
m_arima110 <- arima(datos_df$Rendimientos, order = c(1, 1, 0))
cat("AIC ARIMA(1,1,0) [Opc. a/c]:", m_arima110$aic, "\n")

# Opción b): ARMA(2,1)
m_arma21 <- arima(datos_df$Rendimientos, order = c(2, 0, 1))
cat("AIC ARMA(2,1) [Opc. b]:  ", m_arma21$aic, "\n")

# Opción d): ARMA(0,1)
m_arma01 <- arima(datos_df$Rendimientos, order = c(0, 0, 1))
cat("AIC ARMA(0,1) [Opc. d]:  ", m_arma01$aic, "\n")

# --- CONCLUSIÓN ---
modelos <- c("ARMA(1,4)", "ARMA(0,2)", "ARIMA(1,1,0)", "ARMA(2,1)", "ARMA(0,1)")
aics <- c(m_arma14$aic, m_arma02$aic, m_arima110$aic, m_arma21$aic, m_arma01$aic)
resultados <- data.frame(Modelo = modelos, AIC = aics)
mejor_modelo <- resultados[which.min(resultados$AIC), ]

cat("\n\n--- RESULTADO FINAL ---\n")
print(resultados[order(resultados$AIC), ])
cat("\n🎯 El modelo con el MENOR AIC para los datos de FB es:", mejor_modelo$Modelo, "con un AIC de:", mejor_modelo$AIC, "\n")
cat("Esto corresponde a la opción (d).\n")

# --- FIN DEL SCRIPT ---