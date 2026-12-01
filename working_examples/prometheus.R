library(rwf)
library(httr)
library(jsonlite)
library(xts)
library(zoo)
library(plotly)

prometheus_url<-"http://pip1.crabdance.com:1507/api/v1/query_range"
query_expression<-"humidity"

# Prometheus sends at most 11,000 points per series: at one point per hour, 458 days at most
end_time<-as.POSIXct(trunc(Sys.time(),units="hours"))
start_time<-end_time-450*24*60*60
step<-"1h"

query_params<-list(query=query_expression,
                   start=format(start_time,"%Y-%m-%dT%H:%M:%SZ",tz="UTC"),
                   end=format(end_time,"%Y-%m-%dT%H:%M:%SZ",tz="UTC"),
                   step=step)
response<-GET(prometheus_url,query=query_params)

query_result<-content(response,as="text",encoding="UTF-8")
query_result_json<-fromJSON(query_result,flatten=TRUE,simplifyDataFrame=TRUE)
if(query_result_json$status!="success") stop(query_result_json$error)
time_series_data<-data.frame(apply(query_result_json$data$result[[1]][[1]],2,as.numeric))
names(time_series_data)[2]<-query_expression

xts_data<-xts(as.numeric(time_series_data[,2]),
              order.by=as.POSIXct(time_series_data[,1]))

names(xts_data)<-query_expression
# hours without a reading would shift the daily cycle in decompose():
# put the readings on a regular hourly grid and fill those hours by interpolation
hourly_grid<-xts(order.by=seq(start(xts_data),end(xts_data),by="hour"))
ts_data<-as.ts(zooreg(na.approx(merge(xts_data,hourly_grid)),deltat=1/24))
autoplot(decompose(ts_data))

xtsdf<-data.frame(xts_data)
xtsdf$date<-row.names(xtsdf)

plot_ly(data=xtsdf,x=~date,y=xtsdf[,query_expression],type="scatter",mode="lines",name=query_expression) %>%
  add_lines(x=~date,y=~zoo::rollmean(as.numeric(xtsdf[,query_expression]),k=10,align="center",fill=NA),
            type="scatter",mode="lines",name="Smoothed") %>%
  layout(title="",xaxis=list(title="Date"),
         yaxis=list(title=query_expression))




