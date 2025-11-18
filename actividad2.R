# ####################################################################################
# Tutorial Analítica Financiera. Modelos de Ajuste y Pronóstico (Versión Moderna)
# ####################################################################################

# --> PASO 1: CONFIGURACIÓN INICIAL
# ------------------------------------------------------------------------------------
# Es una buena práctica instalar paquetes una sola vez en la consola, no en el script.
# install.packages(c("quantmod", "forecast", "ggplot2", "tseries", "TSA", "Metrics", 
#                    "lmtest", "tsfeatures", "dplyr", "timetk"))

# --> Cargar todas las librerías necesarias una sola vez al inicio.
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

# --> PASO 2: OBTENCIÓN Y PREPARACIÓN DE DATOS
# ------------------------------------------------------------------------------------
# --> Obtenemos y preparamos los datos UNA SOLA VEZ para todo el script.
AMZN_xts <- getSymbols("AMZN", from = "2020-08-01", to = "2021-03-31", src = "yahoo", auto.assign = FALSE)
AMZN_xts <- na.omit(AMZN_xts)
AMZN_close <- AMZN_xts[, 4] # Columna 4: Precios de Cierre

# --> Graficamos la serie completa
plot(AMZN_close, main = "Precios de Cierre de AMZN", ylab = "Precio")

# --> Partimos la serie en entrenamiento (train) y prueba (test). Usaremos el 90% para entrenar.
h <- round(length(AMZN_close) * 0.10) # 10% para prueba es más robusto
train <- AMZN_close[1:(nrow(AMZN_close) - h), ]
test <- AMZN_close[(nrow(AMZN_close) - h + 1):nrow(AMZN_close), ]

cat("Datos de entrenamiento:", length(train), "\n")
cat("Datos de prueba (h):", length(test), "\n")

# --> Ahora podemos analizar las características de la serie de entrenamiento
cat("\nAnálisis de la serie de entrenamiento:\n")
print(paste("Entropía:", entropy(train)))
print(paste("No linealidad:", nonlinearity(train)))


# ####################################################################################
# MODELO 1: ARIMA
# ####################################################################################
# --> La mejor práctica es dejar que auto.arima() encuentre el mejor modelo.
mod_arima <- auto.arima(train, seasonal = FALSE, lambda = "auto") # lambda ayuda a estabilizar la varianza

# --> Ver el resumen del modelo que encontró auto.arima
cat("\n--- Modelo ARIMA Automático ---\n")
summary(mod_arima)

# --> Diagnóstico moderno de residuos. Buscamos p-valor > 0.05 (residuos son ruido blanco).
checkresiduals(mod_arima)

# --> Generamos el pronóstico
pron_arima <- forecast(mod_arima, h = h)

# --> Graficamos el pronóstico
autoplot(pron_arima, include = 100) +
  ggtitle("Pronóstico ARIMA para AMZN")


# ####################################################################################
# MODELO 2: SUAVIZAMIENTO EXPONENCIAL (ETS)
# ####################################################################################
# --> ets() prueba automáticamente todos los modelos de suavizamiento y elige el mejor.
mod_ets <- ets(train, lambda = "auto")

# --> Ver el resumen del modelo encontrado
cat("\n--- Modelo ETS Automático ---\n")
summary(mod_ets)

# --> Diagnóstico de residuos
checkresiduals(mod_ets)

# --> Generamos el pronóstico
pron_ets <- forecast(mod_ets, h = h)

# --> Graficamos el pronóstico
autoplot(pron_ets, include = 100) +
  ggtitle("Pronóstico ETS para AMZN")


# ####################################################################################
# MODELO 3: RED NEURONAL (NNETAR)
# ####################################################################################
# --> nnetar() crea una red neuronal autorregresiva.
mod_nnetar <- nnetar(train, lambda = "auto")

# --> Ver la arquitectura de la red
cat("\n--- Modelo Red Neuronal (nnetar) ---\n")
print(mod_nnetar)

# --> Generamos el pronóstico
pron_nnetar <- forecast(mod_nnetar, h = h)

# --> Graficamos el pronóstico
autoplot(pron_nnetar, include = 100) +
  ggtitle("Pronóstico con Red Neuronal para AMZN")


# ####################################################################################
# PASO FINAL: COMPARACIÓN DE MODELOS
# ####################################################################################

# --> Calculamos las métricas para cada pronóstico
rmse_arima <- rmse(as.vector(test), as.vector(pron_arima$mean))
mape_arima <- mape(as.vector(test), as.vector(pron_arima$mean))

rmse_ets <- rmse(as.vector(test), as.vector(pron_ets$mean))
mape_ets <- mape(as.vector(test), as.vector(pron_ets$mean))

rmse_nnetar <- rmse(as.vector(test), as.vector(pron_nnetar$mean))
mape_nnetar <- mape(as.vector(test), as.vector(pron_nnetar$mean))

# --> Creamos una tabla final con todos los resultados para comparar fácilmente.
modelos <- c(
  paste("ARIMA", paste(mod_arima$arma[c(1,6,2)], collapse = ",")),
  paste("ETS", mod_ets$method),
  mod_nnetar$method
)

rmse_vals <- c(rmse_arima, rmse_ets, rmse_nnetar)
mape_vals <- c(mape_arima, mape_ets, mape_nnetar)

resultados <- data.frame(
  Modelo = modelos,
  RMSE = rmse_vals,
  MAPE = mape_vals
)

# --> Ahora sí, imprimimos la tabla de resultados.
cat("\n\n--- Tabla de Resultados Finales ---\n")
print(resultados)


# --> GRÁFICO FINAL USANDO EL DATA FRAME TIDY <--

# 1. Convertimos el objeto xts original a un data frame tidy
AMZN_full_tidy <- tk_tbl(AMZN_close, rename_index = "date") %>%
  rename(price = AMZN.Close)

# 2. Creamos data frames para cada pronóstico (también necesitan la columna de fecha)
dates_forecast <- tk_tbl(test, rename_index = "date") %>% pull(date) # Sacamos las fechas del set de prueba

pron_arima_tidy  <- data.frame(date = dates_forecast, price = as.numeric(pron_arima$mean))
pron_ets_tidy    <- data.frame(date = dates_forecast, price = as.numeric(pron_ets$mean))
pron_nnetar_tidy <- data.frame(date = dates_forecast, price = as.numeric(pron_nnetar$mean))


# 3. Creamos el gráfico con ggplot2 (mucho más flexible que autoplot)
ggplot(AMZN_full_tidy, aes(x = date, y = price)) +
  geom_line(aes(color = "Datos Reales"), size = 1) + # Línea de datos históricos
  
  # Añadimos las líneas de los pronósticos
  geom_line(data = pron_arima_tidy, aes(x = date, y = price, color = "Pronóstico ARIMA"), linetype = "dashed") +
  geom_line(data = pron_ets_tidy, aes(x = date, y = price, color = "Pronóstico ETS"), linetype = "dashed") +
  geom_line(data = pron_nnetar_tidy, aes(x = date, y = price, color = "Pronóstico NNETAR"), linetype = "dashed") +
  
  # Títulos y etiquetas
  ggtitle("Comparación de Pronósticos vs Datos Reales de AMZN") +
  xlab("Fecha") + 
  ylab("Precio de Cierre") +
  
  # Leyenda y colores
  scale_color_manual(name = "Series",
                     values = c("Datos Reales" = "black", 
                                "Pronóstico ARIMA" = "blue", 
                                "Pronóstico ETS" = "red", 
                                "Pronóstico NNETAR" = "green")) +
  theme_minimal() # Un tema limpio