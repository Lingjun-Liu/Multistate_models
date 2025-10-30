#####4.2多状态和预期寿命#####

library(msm)
library(nnet)
library(elect)
# 仅修改1和2，其他值保持不变
iadllong <- iadllong %>%
  mutate(class = case_when(
    class == 1 ~ 0,
    class == 2 ~ 1,
    TRUE ~ class  # 其他值不变
  ))
#状态表  
statetable.msm(iadl, id, data = iadllong)    
#定义转换矩阵  
Q <-rbind( c( 0,0.001, 0.001), c( 0.001, 0, 0.001 ), c( 0, 0, 0 ) )   
#####model1 空模型#####
model1<- msm(iadl~age, subject = id, 
             data = iadllong, center = FALSE, 
             censor=9999,censor.states=c(1,2),
             qmatrix = Q, death = 3, 
             control = list(reltol = 1e-8, maxit = 1000, fnscale = 100000))

####model2 -baseline#####
model2<- msm(iadl~age, 
             subject = id, 
             data = iadllong, 
             center = FALSE, 
             covariates = list("1-2"=~qishi1,
                               "2-1"=~qishi1,
                               "2-3"=~qishi1),
             censor=9999,censor.states=c(1,2),
             qmatrix = Q, death = 3,
             control = list(reltol = 1e-8, maxit = 1000, fnscale = 100000))
#输出结果的命令
qnames <- c("q12", "q13", "q21", "q23")
b <- model2$estimates
SE <- sqrt(diag(model2$covmat))
t <- b / SE  
p <- 2 * pnorm(-abs(t)) 
HR <- exp(b)
lower_CI <- exp(b - 1.96 * SE)
upper_CI <- exp(b + 1.96 * SE)
CI <- paste0("(", round(lower_CI, 3), ", ", round(upper_CI, 3), ")")
mark <- ifelse(p < 0.001, "***",
               ifelse(p < 0.01, "**",
                      ifelse(p < 0.05, "*", "")))
print(cbind(q=qnames, HR=round(HR,3), CI, mark), quote=FALSE)


####model3 baseline + x#####
model3<- msm(iadl~age, 
             subject = id, 
             data = iadllong, 
             center = FALSE, 
             covariates = list("1-2"=~age+qishi1+a1+edu+hunyin+manbing1+duanlian+juzhudi+duilie1+income,
                               "2-3"=~age+qishi1+a1+edu+hunyin+manbing1+duanlian+juzhudi+duilie1+income,
                               "2-1"=~age+qishi1+a1+edu+hunyin+manbing1+duanlian+juzhudi+duilie1+income) ,
             censor=9999,censor.states=c(1,2),
             qmatrix = Q, death = 3, 
             control = list(reltol = 1e-8, maxit = 1000, fnscale = 100000))
#输出结果的命令
hazard.msm(model3)
qnames <- c("q12", "q13", "q21", "q23")
b <- model3$estimates
SE <- sqrt(diag(model3$covmat))
t <- b / SE  
p <- 2 * pnorm(-abs(t)) 
HR <- exp(b)
lower_CI <- exp(b - 1.96 * SE)
upper_CI <- exp(b + 1.96 * SE)
CI <- paste0("(", round(lower_CI, 3), ", ", round(upper_CI, 3), ")")
mark <- ifelse(p < 0.001, "***",
               ifelse(p < 0.01, "**",
                      ifelse(p < 0.05, "*", "")))
print(cbind( HR=round(HR,3), CI, mark), quote=FALSE)

####model4 -class#####
model4<- msm(iadl~age, 
             subject = id, 
             data = iadllong, 
             center = FALSE, 
             covariates = list("1-2"=~class,
                               "2-1"=~class,
                               "2-3"=~class),
             censor=9999,censor.states=c(1,2),
             qmatrix = Q, death = 3,
             control = list(reltol = 1e-8, maxit = 1000, fnscale = 100000))
#输出结果的命令
qnames <- c("q12", "q13", "q21", "q23")
b <- model4$estimates
SE <- sqrt(diag(model4$covmat))
t <- b / SE  
p <- 2 * pnorm(-abs(t)) 
HR <- exp(b)
lower_CI <- exp(b - 1.96 * SE)
upper_CI <- exp(b + 1.96 * SE)
CI <- paste0("(", round(lower_CI, 3), ", ", round(upper_CI, 3), ")")
mark <- ifelse(p < 0.001, "***",
               ifelse(p < 0.01, "**",
                      ifelse(p < 0.05, "*", "")))
print(cbind( HR=round(HR,3), CI, mark), quote=FALSE)

####model5 class + x#####
model5<- msm(iadl~age, 
             subject = id, 
             data = iadllong, 
             center = FALSE, 
             covariates = list("1-2"=~age+class+a1+edu+hunyin+manbing1+duanlian+juzhudi+duilie1+income,
                               "2-3"=~age+class+a1+edu+hunyin+manbing1+duanlian+juzhudi+duilie1+income,
                               "2-1"=~age+class+a1+edu+hunyin+manbing1+duanlian+juzhudi+duilie1+income) ,
             censor=9999,censor.states=c(1,2),
             qmatrix = Q, death = 3, 
             control = list(reltol = 1e-8, maxit = 1000, fnscale = 100000))
#输出结果的命令
qnames <- c("q12", "q13", "q21", "q23")
b <- model5$estimates
SE <- sqrt(diag(model5$covmat))
t <- b / SE  
p <- 2 * pnorm(-abs(t)) 
HR <- exp(b)
lower_CI <- exp(b - 1.96 * SE)
upper_CI <- exp(b + 1.96 * SE)
CI <- paste0("(", round(lower_CI, 3), ", ", round(upper_CI, 3), ")")
mark <- ifelse(p < 0.001, "***",
               ifelse(p < 0.01, "**",
                      ifelse(p < 0.05, "*", "")))
print(cbind( HR=round(HR,3), CI, mark), quote=FALSE)

#####model 比较####
logliks <- c(logLik(model1), logLik(model2), logLik(model3), logLik(model4), logLik(model5))
AICs <- AIC(model1,model2,model3,model4,model5)
cbind(logliks, AICs)
#####🩵四、总模spa型#####
# 使用 merge 函数进行合并
merged_data <- merge(iadllong, data1[, c("id", "b26")], by = "id", all.x = TRUE)

# 创建新变量 basespa，将 b26 的值填充进去
iadllong$basespa <- merged_data$b26

####model21 -spa#####
model21<- msm(iadl~age, 
              subject = id, 
              data = iadllong, 
              center = FALSE, 
              covariates = list("1-2"=~basespa,
                                "2-1"=~basespa,
                                "2-3"=~basespa),
              censor=9999,censor.states=c(1,2),
              qmatrix = Q, death = 3,
              control = list(reltol = 1e-8, maxit = 1000, fnscale = 10000))
#输出结果的命令
qnames <- c("q12", "q13", "q21", "q23")
b <- model21$estimates
SE <- sqrt(diag(model21$covmat))
t <- b / SE  
p <- 2 * pnorm(-abs(t)) 
HR <- exp(b)
lower_CI <- exp(b - 1.96 * SE)
upper_CI <- exp(b + 1.96 * SE)
CI <- paste0("(", round(lower_CI, 3), ", ", round(upper_CI, 3), ")")
mark <- ifelse(p < 0.001, "***",
               ifelse(p < 0.01, "**",
                      ifelse(p < 0.05, "*", "")))
print(cbind(q=qnames, HR=round(HR,3), CI, mark), quote=FALSE)

####model31 spa + x#####
model31<- msm(iadl~age, 
              subject = id, 
              data = iadllong, 
              center = FALSE, 
              covariates = list("1-2"=~age+basespa+a1+edu+hunyin+manbing1+duanlian+juzhudi+duilie1+income,
                                "2-3"=~age+basespa+a1+edu+hunyin+manbing1+duanlian+juzhudi+duilie1+income,
                                "2-1"=~age+basespa+a1+edu+hunyin+manbing1+duanlian+juzhudi+duilie1+income) ,
              censor=9999,censor.states=c(1,2),
              qmatrix = Q, death = 3, 
              control = list(reltol = 1e-8, maxit = 1000, fnscale = 100000))
#输出结果的命令
hazard.msm(model31)
qnames <- c("q12", "q13", "q21", "q23")
b <- model3$estimates
SE <- sqrt(diag(model31$covmat))
t <- b / SE  
p <- 2 * pnorm(-abs(t)) 
HR <- exp(b)
lower_CI <- exp(b - 1.96 * SE)
upper_CI <- exp(b + 1.96 * SE)
CI <- paste0("(", round(lower_CI, 3), ", ", round(upper_CI, 3), ")")
mark <- ifelse(p < 0.001, "***",
               ifelse(p < 0.01, "**",
                      ifelse(p < 0.05, "*", "")))
print(cbind( HR=round(HR,3), CI, mark), quote=FALSE)

####model41 -class#####
model41<- msm(iadl~age, 
              subject = id, 
              data = iadllong, 
              center = FALSE, 
              covariates = list("1-2"=~class,
                                "2-1"=~class,
                                "2-3"=~class),
              censor=9999,censor.states=c(1,2),
              qmatrix = Q, death = 3,
              control = list(reltol = 1e-8, maxit = 1000, fnscale = 100000))
#输出结果的命令
qnames <- c("q12", "q13", "q21", "q23")
b <- model4$estimates
SE <- sqrt(diag(model4$covmat))
t <- b / SE  
p <- 2 * pnorm(-abs(t)) 
HR <- exp(b)
lower_CI <- exp(b - 1.96 * SE)
upper_CI <- exp(b + 1.96 * SE)
CI <- paste0("(", round(lower_CI, 3), ", ", round(upper_CI, 3), ")")
mark <- ifelse(p < 0.001, "***",
               ifelse(p < 0.01, "**",
                      ifelse(p < 0.05, "*", "")))
print(cbind( HR=round(HR,3), CI, mark), quote=FALSE)

####model5 class + x#####
model5<- msm(iadl~age, 
             subject = id, 
             data = iadllong, 
             center = FALSE, 
             covariates = list("1-2"=~age+class+a1+edu+hunyin+manbing1+duanlian+juzhudi+duilie1+income,
                               "2-3"=~age+class+a1+edu+hunyin+manbing1+duanlian+juzhudi+duilie1+income,
                               "2-1"=~age+class+a1+edu+hunyin+manbing1+duanlian+juzhudi+duilie1+income) ,
             censor=9999,censor.states=c(1,2),
             qmatrix = Q, death = 3, 
             control = list(reltol = 1e-8, maxit = 1000, fnscale = 100000))
#输出结果的命令
qnames <- c("q12", "q13", "q21", "q23")
b <- model5$estimates
SE <- sqrt(diag(model5$covmat))
t <- b / SE  
p <- 2 * pnorm(-abs(t)) 
HR <- exp(b)
lower_CI <- exp(b - 1.96 * SE)
upper_CI <- exp(b + 1.96 * SE)
CI <- paste0("(", round(lower_CI, 3), ", ", round(upper_CI, 3), ")")
mark <- ifelse(p < 0.001, "***",
               ifelse(p < 0.01, "**",
                      ifelse(p < 0.05, "*", "")))
print(cbind( HR=round(HR,3), CI, mark), quote=FALSE)

#####model 比较####
logliks <- c(logLik(model1), logLik(model2), logLik(model3), logLik(model4), logLik(model5))
AICs <- AIC(model1,model2,model3,model4,model5)
cbind(logliks, AICs)

#####💗五、总模型画图#####
library(sysfonts)
library(showtextdb)
library(showtext)
showtext_auto()
# 计算各个变量的均值
mean_a1 <- mean(kuaniadl$a1, na.rm = TRUE)
mean_edu <- mean(kuaniadl$edu, na.rm = TRUE)
mean_hunyin <- mean(kuaniadl$hunyin, na.rm = TRUE)
mean_manbing1 <- mean(kuaniadl$manbing1, na.rm = TRUE)
mean_duanlian1 <- mean(kuaniadl$duanlian1, na.rm = TRUE)
mean_juzhudi <- mean(kuaniadl$juzhudi, na.rm = TRUE)
mean_duilie1 <- mean(kuaniadl$duilie1, na.rm = TRUE)
# 将结果存储在一个列表中
meaniadl <- list(
  mean_a1 = mean_a1, 
  mean_edu = mean_edu, 
  mean_hunyin = mean_hunyin, 
  mean_manbing1 = mean_manbing1, 
  mean_duanlian1 = mean_duanlian1,
  mean_juzhudi = mean_juzhudi, 
  mean_duilie1 = mean_duilie1
)
# 一次性打印所有结果
print(meaniadl)
#画图
# 设置图形背景颜色为白色
par(bg = "white")

# 定义转换
transitions <- matrix(c(1, 2,
                        1, 3,
                        2, 1,
                        2, 3), ncol = 2, byrow = TRUE)

# 定义线型：4种不同的虚线
lty_values <- c(4, 3, 1, 5)

# 绘制class=2 negative的转换图（调整颜色）
haz1 <- hazards(model5,
                b.covariates = list(age=-25,class=2,a1=1,edu=0.4,hunyin=0.3,manbing1=0.5,duanlian1=0.2,juzhudi=0.4,duilie1=0.6),
                no.years = 35, max.haz = 1, age.shift = -90,
                trans = transitions,
                col = c("blue", "white", "blue", "blue"), # 第二条线为白色
                lty = lty_values,
                LEGEND = FALSE)

# 允许在同一个图形上添加新的图形
par(new = TRUE)

# 绘制class=1 positive的转换图（调整颜色）
haz0 <- hazards(model5,
                b.covariates = list(age=-25,class=1,a1=1,edu=0.4,hunyin=0.3,manbing1=0.5,duanlian1=0.2,juzhudi=0.4,duilie1=0.6),
                no.years = 35, max.haz = 1, age.shift = -90,
                trans = transitions,
                col = c("black", "white", "black", "black"), # 第二条线为白色
                lty = lty_values,
                LEGEND = FALSE)

# 图例标签
legend_labels_transitions <- c("state1->state2", "state2->state1", "state2->state3")
legend_labels_groups <- c("positive", "negative")
# 合并图例标签
combined_legend_labels <- c(legend_labels_transitions, legend_labels_groups)
# 设置图例线型，点符号和颜色
combined_lty <- c(1, 2, 3, NA, NA)  # 前三个是线型，后两个是空值
combined_pch <- c(NA, NA, NA, 15, 15)  # 前三个是空值，后两个是实心方块
combined_col <- c("black", "black", "black", "blue", "black")  # 颜色
# 添加合并的图例，位置在左上角
legend("topleft",
       legend = combined_legend_labels,
       lty = combined_lty,  # 合并的线型
       pch = combined_pch,  # 合并的点符号
       col = combined_col,  # 合并的颜色
       cex = 0.8)
