# ####################################################################################
# Actividad Final: Analítica Financiera - Redes Neuronales
# ####################################################################################

# --> PASO 1: CONFIGURACIÓN INICIAL
# ------------------------------------------------------------------------------------
# Cargar todas las librerías necesarias
library(quantmod)
library(forecast)
library(ggplot2)
library(tseries)
library(TSA)
library(Metrics)
library(lmtest)
library(tsfeatures)
library(dplyr)      
library(timetk)     

# --> Configuración global
options(digits = 3)
options(warn = -1)

# --> PASO 2: OBTENCIÓN Y PREPARACIÓN DE DATOS (Instrucción 2)
# ------------------------------------------------------------------------------------
# Obtenemos los precios de cierre para SPY
SPY_xts <- getSymbols("SPY", from = "2021-05-01", to = "2021-05-31", src = "yahoo", auto.assign = FALSE)
SPY_xts <- na.omit(SPY_xts)
SPY_close <- SPY_xts[, 4] # Columna 4: Precios de Cierre

# --> PASO 3: GRÁFICA DE PRECIOS (Instrucción 3)
# ------------------------------------------------------------------------------------
plot(SPY_close, main = "Precios de Cierre de SPY", ylab = "Precio")

# --> PASO 4: SEPARACIÓN DE DATOS (Instrucción 4)
# ------------------------------------------------------------------------------------
# Partimos la serie en entrenamiento (train) y prueba (test). Usaremos el 7% para prueba.
h <- round(length(SPY_close) * 0.07) # 7% para prueba
train <- SPY_close[1:(nrow(SPY_close) - h), ]
test <- SPY_close[(nrow(SPY_close) - h + 1):nrow(SPY_close), ]

# --> PASO 5: IDENTIFICAR H (Instrucción 5)
# ------------------------------------------------------------------------------------
cat("Datos de entrenamiento:", length(train), "
")
cat("Datos de prueba (h):", h, "
")


# ####################################################################################
# MODELO 1: RED NEURONAL (NNETAR) - AUTOMÁTICO
# ####################################################################################

# --> PASO 6: AJUSTAR MODELO NNETAR AUTOMÁTICO (Instrucción 6)
# ------------------------------------------------------------------------------------
# nnetar() con transformación Box-Cox automática
mod_nnetar_auto <- nnetar(train, lambda = "auto")

# --> PASO 8: GENERAR PRONÓSTICO (Instrucción 8)
# ------------------------------------------------------------------------------------
pron_nnetar_auto <- forecast(mod_nnetar_auto, h = h)

# --> PASO 7: GRÁFICA DEL PRONÓSTICO (Instrucción 7)
# ------------------------------------------------------------------------------------
# Incluimos 50 observaciones para un mejor contexto visual, aunque la serie es corta.
autoplot(pron_nnetar_auto, include = 50) +
  ggtitle("Pronóstico NNETAR (Automático) para SPY") +
  ylab("Precio")

# --> PASO 9: CARACTERÍSTICAS DEL MODELO (Instrucción 9)
# ------------------------------------------------------------------------------------
cat("
--- Modelo Red Neuronal (Automático) ---
")
print(mod_nnetar_auto)


# ####################################################################################
# MODELO 2: RED NEURONAL (NNETAR) - MANUAL AR(1)
# ####################################################################################

# --> PASO 10: AJUSTAR MODELO NNETAR CON AR(1) (Instrucción 10)
# ------------------------------------------------------------------------------------
# Forzamos el modelo a usar solo un retraso (p=1)
mod_nnetar_ar1 <- nnetar(train, p = 1, lambda = "auto")

# --> PASO 12: GENERAR PRONÓSTICO (Instrucción 12)
# ------------------------------------------------------------------------------------
pron_nnetar_ar1 <- forecast(mod_nnetar_ar1, h = h)

# --> PASO 11: GRÁFICA DEL PRONÓSTICO (Instrucción 11)
# ------------------------------------------------------------------------------------
autoplot(pron_nnetar_ar1, include = 50) +
  ggtitle("Pronóstico NNETAR (AR=1) para SPY") +
  ylab("Precio")

cat("
--- Modelo Red Neuronal (AR=1) ---
")
print(mod_nnetar_ar1)


# ####################################################################################
# PASO FINAL: COMPARACIÓN DE ERRORES DE PRONÓSTICO
# ####################################################################################

# --> PASO 13: Asegurar que la librería Metrics está activa (hecho al inicio)

# --> PASO 14 & 15: ERRORES DEL MODELO AUTOMÁTICO
# ------------------------------------------------------------------------------------
rmse_auto <- rmse(as.vector(test), as.vector(pron_nnetar_auto$mean))
mape_auto <- mape(as.vector(test), as.vector(pron_nnetar_auto$mean))

cat("

--- Errores del Modelo NNETAR Automático ---
")
print(paste("RMSE:", rmse_auto))
print(paste("MAPE:", mape_auto))


# --> PASO 16 & 17: ERRORES DEL MODELO AR(1)
# ------------------------------------------------------------------------------------
rmse_ar1 <- rmse(as.vector(test), as.vector(pron_nnetar_ar1$mean))
mape_ar1 <- mape(as.vector(test), as.vector(pron_nnetar_ar1$mean))

cat("
--- Errores del Modelo NNETAR AR(1) ---
")
print(paste("RMSE:", rmse_ar1))
print(paste("MAPE:", mape_ar1))

# --> Creamos una tabla final con todos los resultados para comparar fácilmente.
resultados <- data.frame(
  Modelo = c(mod_nnetar_auto$method, mod_nnetar_ar1$method),
  RMSE = c(rmse_auto, rmse_ar1),
  MAPE = c(mape_auto, mape_ar1)
)

cat("

--- Tabla de Resultados Finales ---
")
print(resultados)
