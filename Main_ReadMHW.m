
%------------------------------------------------------------------------------------------------------------------%
%----------                  Compute MHW mean Metrics used in Combes et al. (submitted)                  ----------%
%---------- "Global Impacts of Sea Surface Temperature Uncertainty on Marine Heatwave Characterization"  ----------%
%----------                                                                                              ----------%
%----------  SST product downloaded from CMEMS and stored in Data/                                       ----------%
%----------  Tested in Matlab 2022b and 2025b                                                            ----------%
%------------------------------------------------------------------------------------------------------------------%
%
%
%  Adapted from 
%  Zhao, Z., & Marin, M. (2019). A MATLAB toolbox to detect and analyze marine heatwaves. Journal of Open Source Software, 4(33), 1124, https://doi.org/10.21105/joss.01124



clear all;close all

% "MC2-MHW":
MC2_MHW=0;   % Choose 1 to compute MHW from perturbed sst time series - Monte Carlo ensemble
% "UA-MHW":
UA_MHW=1;    % Choose 1 to compute UA-MHW


% Generate Gaussian analysis-error realizations, temporally correlated
% with a 2-day decorrelation timescale (AR(1) process)
%
if MC2_MHW==1
    tau = 2;                          % decorrelation timescale [days]
    rho = exp(-1/tau);
    nt  = 14610;                      % number of time steps, must match SST time length
    Nens_total = 100;                 % number of members in Monte Carlo ensemble
    Z_randn = zeros(nt, Nens_total);
    for m = 1:Nens_total
        e = zeros(nt,1);
        e(1) = randn;
        for t = 2:nt
            e(t) = rho*e(t-1) + sqrt(1-rho^2)*randn;   % AR(1) recursion
        end
        Z_randn(:,m) = e;                              % unit variance by construction
    end
end



% ---------------------------------------------------------
% Read Input files
% ---------------------------------------------------------

files2read = ['Data/ESACCI-GLO-SST-L4-REP-OBS-SST_1796994841236.nc'];

time = ncread(files2read,'time');
time = double(time)/3600/24 + datenum(1970,1,1);

LON = ncread(files2read,'longitude');
LAT = ncread(files2read,'latitude');

sst = ncread(files2read,'analysed_sst') - 273.15;
sst_error = ncread(files2read,'analysed_sst_uncertainty');
mask = sst(:,:,1)*0 + 1;

maskice = ncread(files2read,'mask');
maskice(maskice ~= 1) = NaN;



% ---------------------------------------------------------
% MHW Detection
% ---------------------------------------------------------

year_start = 1982;                              % Period Analyzed - Start
year_end = 2021;                                % Period Analyzed - End

cli_start = datenum(year_start,1,1);            % Period Climatology - Start
cli_end = datenum(year_end,12,31);              % Period Climatology - End

mhw_start = datenum(year_start,1,1);
mhw_end = datenum(year_end,12,31);

% Monte Carlo - Perturbed SST
if MC2_MHW==1
    Nens_id = 1;                                % Member id
    sst_b = sst .* maskice + sst_error .* reshape(Z_randn(:,Nens_id),1,1,[]);
    else
    sst_b = sst .* maskice;
end

[MHW,mclim,m90,mhw_ts,category_ts,mhw_ts_err, category_ts_time] = detect_MHW( ...
    sst_b, sst_error, time, ...
    cli_start,cli_end, mhw_start,mhw_end, ...
    'smoothPercentileWidth',0);



% ---------------------------------------------------------
% Compute MHW Metrics and save into Matlab Structure
% ---------------------------------------------------------

clear MHWmean
MHWmean=struct();
MHWmean.LON = LON;
MHWmean.LAT = LAT;
MHWmean.MASK = mask;
		
metric_used={'Days','MeanInt','CumInt','MeanIntErr','CumIntErr','UA_MHWDays', ...
             'Ratio_MeanIntErr','Ratio_CumIntErr','OnsetErr','OffsetErr','Duration'};
for i=1:length(metric_used);
    eval(['[MHWmean.' metric_used{i} ']=mean_MHWmetrics(MHW,mhw_ts,mhw_ts_err,category_ts_time,year_start,' '''' 'Metric' '''' ',' 'metric_used{i}' ');'])
end



% ---------------------------------------------------------
% Plot Data
% ---------------------------------------------------------

fig = figure('Position',[100 100 1500 800]);
tl  = tiledlayout(2,3,'TileSpacing','compact','Padding','compact');
title(tl, '1982-2021 averaged MHW metrics - Mallorca (SPAIN)', 'FontWeight','bold', 'FontSize',16)
vars = { MHWmean.Days,        'MHW days [#days/yr]',                              'thermal';
         MHWmean.MeanInt,     'MHW mean intensity [°C]',                          'parula';
         MHWmean.CumInt,      'MHW cumulative intensity [°C.days]',               'parula';
         MHWmean.Duration,    'MHW duration [days]',                              'amp';
         MHWmean.MeanIntErr,  'SST uncertainty averaged over MHW events [°C]',    'parula';
         MHWmean.UA_MHWDays,  'UA-MHW days [#days/yr]',                           'thermal' };

for k = 1:size(vars,1)
    nexttile
    VAR2PLOT = vars{k,1} .* MHWmean.MASK;
    pcolor(MHWmean.LON, MHWmean.LAT, VAR2PLOT')
    shading flat
    if strcmpi(vars{k,3},'parula')
        colormap(gca, vars{k,3})
    else
	  cmocean(vars{k,3})
    end
    colorbar
    set(gca,'box','on','DataAspectRatio',[1 1 1])
    title(vars{k,2})
end



