function [mean_metric]=mean_MHWmetrics(MHW,mhw_ts,mhw_ts_err,category_ts_time,data_start,varargin)


paramNames = {'Metric'};
defaults   = {'Frequency'};

[vMetric]...
    = internal.stats.parseArgs(paramNames, defaults, varargin{:});

MetricNames = {'Duration','MaxInt','MeanInt','CumInt','Days', ...
               'MeanIntErr','CumIntErr', ...
               'Ratio_MeanIntErr','Ratio_CumIntErr', 'UA_MHWDays',...
		   'OnsetErr','OffsetErr'};
vMetric = internal.stats.getParamVal(vMetric,MetricNames,...
    '''Metric''');

[x,y,~]=size(mhw_ts);
MHW=MHW{:,:};



switch vMetric
    case 'Duration'
       
        mean_metric = accumarray([MHW(:,8), MHW(:,9)],MHW(:,3),[x y],@nanmean,NaN);
        
    case 'MaxInt'
        
        mean_metric = accumarray([MHW(:,8), MHW(:,9)],MHW(:,4),[x y],@nanmean,NaN);
       
    case 'MeanInt'
        
        mean_metric = accumarray([MHW(:,8), MHW(:,9)],MHW(:,5),[x y],@nanmean,NaN);
        
    case 'CumInt'

        mean_metric = accumarray([MHW(:,8), MHW(:,9)],MHW(:,7),[x y],@nanmean,NaN);
      
    case 'MeanIntErr'

        mean_metric = accumarray([MHW(:,8), MHW(:,9)],MHW(:,11),[x y],@nanmean,NaN);
        
    case 'CumIntErr'
        
        mean_metric = accumarray([MHW(:,8), MHW(:,9)],MHW(:,12),[x y],@nanmean,NaN);

    case 'OnsetErr'
        
        mean_metric = accumarray([MHW(:,8), MHW(:,9)],MHW(:,13),[x y],@nanmean,NaN);
         
    case 'OffsetErr'
        
        mean_metric = accumarray([MHW(:,8), MHW(:,9)],MHW(:,14),[x y],@nanmean,NaN);
        
    case 'Ratio_MeanIntErr'
        
        mean_metric = accumarray([MHW(:,8), MHW(:,9)],MHW(:,11)./MHW(:,5),[x y],@nanmean,NaN);
		 
    case 'Ratio_CumIntErr'
                
        mean_metric = accumarray([MHW(:,8), MHW(:,9)],MHW(:,12)./MHW(:,7),[x y],@nanmean,NaN);
        
    case 'Days'
        
        period_used=datenum(data_start,1,1):(datenum(data_start,1,1)+size(mhw_ts,3)-1);
        period_used=datevec(period_used);
        years_mhw=unique(period_used(:,1),'rows');

        mean_metric=nansum(~isnan(mhw_ts),3)./length(years_mhw);
        
    case 'UA_MHWDays'
        
        period_used=datenum(data_start,1,1):(datenum(data_start,1,1)+size(mhw_ts,3)-1);
        period_used=datevec(period_used);
        years_mhw=unique(period_used(:,1),'rows');

	  mhw_ts(mhw_ts_err<0)=NaN;
        mean_metric=nansum(~isnan(mhw_ts),3)./length(years_mhw);
        
end
