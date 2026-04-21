%% plot_pscad_datasets_user_friendly.m
clear; clc; close all;

%Colors for plotting

% Blues
deep_blue        = [0, 114, 178]/255;
navy_blue        = [31, 78, 121]/255;
slate_blue       = [70, 102, 144]/255;
steel_blue       = [76, 114, 176]/255;
dark_teal        = [0, 103, 120]/255;

sky_blue         = [86, 180, 233]/255;
powder_blue      = [145, 180, 212]/255;
denim_blue       = [58, 95, 140]/255;
midnight_blue    = [25, 47, 89]/255;
bright_blue      = [0, 102, 204]/255;
electric_blue    = [0, 136, 255]/255;
cyan_blue        = [0, 170, 220]/255;

% Oranges / reds
soft_orange      = [230, 159, 0]/255;
vermillion       = [213, 94, 0]/255;
brick_red        = [196, 78, 82]/255;
dark_red         = [160, 44, 44]/255;
rust             = [183, 97, 26]/255;

amber            = [214, 144, 0]/255;
burnt_orange     = [191, 87, 0]/255;
terracotta       = [176, 102, 74]/255;
bright_orange    = [245, 140, 0]/255;
signal_red       = [220, 50, 47]/255;
crimson_red      = [200, 40, 60]/255;
coral_red        = [230, 110, 90]/255;

% Greens
bluish_green     = [0, 158, 115]/255;
muted_green      = [85, 168, 104]/255;
forest_green     = [40, 120, 80]/255;
sage_green       = [126, 156, 126]/255;

olive_green      = [120, 140, 60]/255;
dark_olive       = [95, 110, 55]/255;
sea_green        = [60, 140, 120]/255;
teal_green       = [0, 128, 128]/255;
bright_green     = [0, 170, 90]/255;
emerald_green    = [0, 150, 100]/255;
lime_green_soft  = [120, 180, 60]/255;

% Purples
royal_purple     = [102, 45, 145]/255;
muted_purple     = [140, 120, 160]/255;
plum             = [128, 90, 128]/255;
lavender_gray    = [160, 150, 180]/255;
deep_violet      = [84, 39, 136]/255;
bright_purple    = [140, 70, 180]/255;
magenta_soft     = [180, 80, 140]/255;

% Browns / earth tones
walnut           = [108, 74, 54]/255;
cocoa            = [123, 85, 70]/255;
taupe            = [140, 120, 100]/255;
sand             = [194, 178, 128]/255;
warm_gray_brown  = [130, 110, 95]/255;

% Grays / neutrals
charcoal         = [54, 69, 79]/255;
dark_gray        = [89, 89, 89]/255;
medium_gray      = [130, 130, 130]/255;
cool_gray        = [120, 130, 145]/255;
slate_gray       = [112, 128, 144]/255;
light_gray       = [180, 180, 180]/255;
graphite         = [70, 70, 80]/255;
black_soft       = [30, 30, 30]/255;

% =========================================================
% Legend anchor presets (AXES-relative normalized coordinates)
% Format: [x y alignRight]
% y = top edge of legend box
% alignRight = false  -> x is left edge
% alignRight = true   -> x is right edge
% =========================================================
legend_anchor_top_left        = [0.03 0.97 false];
legend_anchor_top_left_tight  = [0.05 0.95 false];

legend_anchor_top_right       = [0.97 0.97 true];
legend_anchor_top_right_tight = [0.95 0.95 true];

legend_anchor_bottom_left     = [0.03 0.22 false];
legend_anchor_bottom_right    = [0.97 0.22 true];

legend_anchor_center_left     = [0.05 0.60 false];
legend_anchor_center_right    = [0.95 0.60 true];

legend_anchor_upper_middle    = [0.68 0.97 true];
legend_anchor_lower_middle    = [0.68 0.22 true];

% =========================================================
% Figure window presets
% Format: [left bottom width height] in pixels
% =========================================================
figure_standard         = [100 100 900 520];
figure_standard_right   = [1050 100 900 520];

figure_wide             = [100 100 1100 520];
figure_wide_right       = [1220 100 1100 520];

figure_extra_wide       = [100 100 1300 520];
figure_extra_wide_right = [1450 100 1300 520];

figure_tall             = [100 100 900 700];
figure_tall_right       = [1050 100 900 700];

figure_square           = [100 100 800 800];
figure_square_right     = [950 100 800 800];

figure_compact          = [100 100 750 450];
figure_compact_right    = [900 100 750 450];

figure_paper            = [100 100 1000 600];
figure_paper_right      = [1150 100 1000 600];

figure_presentation         = [100 100 1200 675];
figure_presentation_right   = [1320 100 1200 675];

% =========================================================
% Font size presets
% Format:
% [axisTickFontSize, axisLabelFontSize, titleFontSize]
% =========================================================
font_single_small      = [11 13 14];
font_single_standard   = [12 15 16];
font_single_large      = [13 17 18];

font_double_small      = [16 18 19];
font_double_standard   = [18 21 22];
font_double_large      = [20 24 25];

font_presentation      = [22 26 28];

%% ===================== USER INPUTS =====================

% 1) MAT files to load
matFiles = {
     'C:\Users\Folder1\Simulation.mat'
     'C:\Users\Folder2\Simulation.mat'
     'C:\Users\Folder3\Simulation.mat'
     'C:\Users\Folder4\Simulation.mat'
     'C:\Users\Folder5\Simulation.mat'
     
     };

% 2) Labels for each MAT file (same order as matFiles)
datasetLabels = {
    'Test 1'
    'Test 2'
    'Test 3'
    'Test 4'
    'Test 5'
};

% 3) Figure titles / axis labels
figureTitles = {
    ''
};

figureXLabels = {
    'Time (s)'
};

figureYLabels = {
    'Active Power (kW)'      % Figure 1
    'Frequency (Hz)'         % Figure 2
    'Current (kA)'           % Figure 3
    'Voltage (kV)'           % Figure 4
    'Frequency (Hz)'         % Figure 5
};

%For plotting axis limits empty [] means: use entire space that's needed
%for the specific plot. If no limit is declared, the program will defaut
%to this
% 4) X-axis limits for each figure
figureXLimits = {
    [0.5 6]
};

% 5) Y-axis limits for each figure
figureYLimits = {
    [-2 1.5]
    []
    [0 2000]
};

% 6) Legend font size
legendFontSize = 24;

% 6.5) Legend visibility per figure
showLegends = {
    true
    true
    true
    true
    true
    true
};

% 7) Legend anchors
legendAnchors = {
    legend_anchor_top_right
};

% 8) Figure window size / aspect ratio
figurePositions = {
    figure_paper
    figure_paper
};

% 9) PDF export settings
saveFiguresAsPDF = true;
pdfSaveFolder = 'C:\Users\Desktop\MATLAB_Figures';

pdfFileNames = {
    'GeneralCaseName'
};

pdfFileSuffixes = {
    'SpecificTestName1'
    'SpecificTestName2'
    'SpecificTestName3'
    'SpecificTestName4'
    'SpecificTestName5'
};

% 10) Font preset
fontPreset = font_double_large;

% 11) Derived signal settings

% dq magnitude
derived_Id_name        = 'Id';
derived_Iq_name        = 'Iq';
derived_mag_name       = 'Idq_mag';

% radians -> degrees
derived_delta_w_name   = 'theta_diff';
derived_delta_deg_name = 'delta_w_deg';

% signal subtraction
derived_subtract_signal_1   = 'theta';
derived_subtract_signal_2   = 'thetaGrid';
derived_difference_name     = 'theta_diff_wrap_deg_nopcc';
derived_difference_wrap     = true;
derived_difference_degrees  = true;

% 12) Plot plan
plotPlan = {

    1, 5, 'Pmeas',         '',           '-', steel_blue,       2
    1, 6, 'Pmeas',         '',           '-', crimson_red,      2
    1, 7, 'Pmeas',         '',           '-', lime_green_soft,  2

    2, 5, 'fGrid',         '$f_{Grid}$',         '--', charcoal,        3
    2, 5, 'fPCC',          '($D=10$)',           '-', steel_blue,       3
    2, 6, 'fPCC',          '($D=20$)',           '-', crimson_red,      3
    2, 7, 'fPCC',          '($D=30$)',           '-', lime_green_soft,  3

    3, 5, 'IdGrid',       '',    '-', steel_blue,       3
    3, 6, 'IdGrid',       '',    '-', crimson_red,      3
    3, 7, 'IdGrid',       '',    '-', lime_green_soft,  3

    4, 5, 'Vdpcc',         '',      '-', steel_blue,       3
    4, 6, 'Vdpcc',         '',      '-', crimson_red,      3
    4, 7, 'Vdpcc',         '',      '-', lime_green_soft,  3

    5, 8, 'RoCoF',         '',      '-', steel_blue,       3
    5, 9, 'RoCoF',         '',      '-', crimson_red,      3
    5, 10, 'RoCoF',        '',      '-', lime_green_soft,  3

};

%% =======================================================

nFiles = numel(matFiles);

if numel(datasetLabels) ~= nFiles
    error('datasetLabels must have the same number of entries as matFiles.');
end

datasets = cell(nFiles, 1);
for k = 1:nFiles
    S = load(matFiles{k}, 'dataset');
    datasets{k} = S.dataset;
end

%% --------- ADD DERIVED SIGNALS HERE ---------
for k = 1:nFiles
    ds = datasets{k};

    % Add |Idq| magnitude signal
    ds = add_dq_magnitude_signal(ds, ...
        derived_Id_name, ...
        derived_Iq_name, ...
        derived_mag_name);

    % Add radians -> degrees converted signal
    ds = add_rad_to_deg_signal(ds, ...
        derived_delta_w_name, ...
        derived_delta_deg_name);

    % Add signal difference
    ds = add_signal_difference(ds, ...
        derived_subtract_signal_1, ...
        derived_subtract_signal_2, ...
        derived_difference_name, ...
        derived_difference_wrap, ...
        derived_difference_degrees);

    datasets{k} = ds;
end

figNums = cell2mat(plotPlan(:,1));
uniqueFigs = unique(figNums);

for f = uniqueFigs(:)'
    fig = figure('Color', 'w', 'Units', 'pixels');

    % Figure position
    if numel(figurePositions) == 1
        figPosThisFig = figurePositions{1};
    elseif f <= numel(figurePositions)
        figPosThisFig = figurePositions{f};
    else
        figPosThisFig = figurePositions{1};
    end
    set(fig, 'Position', figPosThisFig);

    ax = axes(fig);
    hold(ax, 'on');
    grid(ax, 'on');
    box(ax, 'on');

    set(ax, 'Color', 'w');
    set(ax, 'FontName', 'Times New Roman', ...
            'FontSize', fontPreset(1), ...
            'LineWidth', 1.0);

    legendEntries = {};

    rowsThisFigure = find(figNums == f);

    for r = rowsThisFigure(:)'
        datasetIdx  = plotPlan{r, 2};
        signalName  = plotPlan{r, 3};
        displayName = plotPlan{r, 4};
        lineStyle   = plotPlan{r, 5};
        lineColor   = plotPlan{r, 6};
        lineWidth   = plotPlan{r, 7};

        if datasetIdx < 1 || datasetIdx > nFiles
            warning('Invalid dataset index %d in plotPlan row %d. Skipping.', datasetIdx, r);
            continue;
        end

        ds = datasets{datasetIdx};

        if ~ismember(signalName, ds.signals.Properties.VariableNames)
            warning('Signal "%s" not found in dataset "%s". Skipping.', ...
                signalName, datasetLabels{datasetIdx});

            similarIdx = contains(lower(ds.signals.Properties.VariableNames), lower(signalName));
            if any(similarIdx)
                fprintf('\nSimilar names in %s:\n', datasetLabels{datasetIdx});
                disp(ds.signals.Properties.VariableNames(similarIdx)');
            end
            continue;
        end

        x = ds.time;
        y = ds.signals.(signalName);

        % X-limit rule for this figure
        if numel(figureXLimits) == 1
            xLimThisFig = figureXLimits{1};
        elseif f <= numel(figureXLimits)
            xLimThisFig = figureXLimits{f};
        else
            xLimThisFig = [];
        end

        if ~isempty(xLimThisFig)
            idxKeep = (x >= xLimThisFig(1)) & (x <= xLimThisFig(2));
            x = x(idxKeep);
            y = y(idxKeep);
        end

        if ~isempty(displayName)
            plot(ax, x, y, ...
                'LineStyle', lineStyle, ...
                'Color', lineColor, ...
                'LineWidth', lineWidth, ...
                'DisplayName', displayName);

            legendEntries{end+1} = displayName;
        else
            plot(ax, x, y, ...
                'LineStyle', lineStyle, ...
                'Color', lineColor, ...
                'LineWidth', lineWidth, ...
                'HandleVisibility', 'off');
        end
    end

    % Title
    if numel(figureTitles) == 1
        title(ax, figureTitles{1}, 'Interpreter', 'none', 'FontSize', fontPreset(3));
    elseif f <= numel(figureTitles)
        title(ax, figureTitles{f}, 'Interpreter', 'none', 'FontSize', fontPreset(3));
    else
        title(ax, sprintf('Figure %d', f), 'Interpreter', 'none', 'FontSize', fontPreset(3));
    end

    % X label
    if numel(figureXLabels) == 1
        xlabel(ax, figureXLabels{1}, 'Interpreter', 'none', 'FontSize', fontPreset(2));
    elseif f <= numel(figureXLabels)
        xlabel(ax, figureXLabels{f}, 'Interpreter', 'none', 'FontSize', fontPreset(2));
    else
        xlabel(ax, 'Time (s)', 'Interpreter', 'none', 'FontSize', fontPreset(2));
    end

    % Y label
    if numel(figureYLabels) == 1
        ylabel(ax, figureYLabels{1}, 'Interpreter', 'none', 'FontSize', fontPreset(2));
    elseif f <= numel(figureYLabels)
        ylabel(ax, figureYLabels{f}, 'Interpreter', 'none', 'FontSize', fontPreset(2));
    else
        ylabel(ax, 'Value', 'Interpreter', 'none', 'FontSize', fontPreset(2));
    end

    % Apply xlim
    if numel(figureXLimits) == 1
        xLimThisFig = figureXLimits{1};
    elseif f <= numel(figureXLimits)
        xLimThisFig = figureXLimits{f};
    else
        xLimThisFig = [];
    end

    if ~isempty(xLimThisFig)
        xlim(ax, xLimThisFig);
    end

    % Apply ylim
    if numel(figureYLimits) == 1
        yLimThisFig = figureYLimits{1};
    elseif f <= numel(figureYLimits)
        yLimThisFig = figureYLimits{f};
    else
        yLimThisFig = [];
    end

    if ~isempty(yLimThisFig)
        ylim(ax, yLimThisFig);
    end

    % Legend visibility rule for this figure
    if numel(showLegends) == 1
        showLegendThisFig = showLegends{1};
    elseif f <= numel(showLegends)
        showLegendThisFig = showLegends{f};
    else
        showLegendThisFig = true;
    end

    % Legend: natural MATLAB size, anchored inside axes
    if showLegendThisFig && ~isempty(legendEntries)
        lgd = legend(ax, legendEntries, ...
            'Interpreter', 'latex', ...
            'FontSize', legendFontSize, ...
            'Location', 'none');

        if numel(legendAnchors) == 1
            anchorThisFig = legendAnchors{1};
        elseif f <= numel(legendAnchors)
            anchorThisFig = legendAnchors{f};
        else
            anchorThisFig = legendAnchors{1};
        end

        drawnow;

        axPos = ax.Position;
        lgd.Units = 'normalized';
        legSize = lgd.Position(3:4);

        xA = anchorThisFig(1);
        yA = anchorThisFig(2);
        alignRight = anchorThisFig(3);

        if alignRight
            xFig = axPos(1) + xA * axPos(3) - legSize(1);
        else
            xFig = axPos(1) + xA * axPos(3);
        end

        yTopFig = axPos(2) + yA * axPos(4);

        lgd.Position = [xFig, yTopFig - legSize(2), legSize(1), legSize(2)];
    end

    % Export as vector PDF
    if saveFiguresAsPDF
        if ~exist(pdfSaveFolder, 'dir')
            mkdir(pdfSaveFolder);
        end

        if numel(pdfFileNames) == 1
            if numel(uniqueFigs) == 1
                pdfBaseName = pdfFileNames{1};
            else
                pdfBaseName = sprintf('%s_Fig%d', pdfFileNames{1}, f);
            end
        elseif f <= numel(pdfFileNames)
            pdfBaseName = pdfFileNames{f};
        else
            pdfBaseName = sprintf('Figure_%d', f);
        end

        if numel(pdfFileSuffixes) == 1
            pdfSuffixThisFig = pdfFileSuffixes{1};
        elseif f <= numel(pdfFileSuffixes)
            pdfSuffixThisFig = pdfFileSuffixes{f};
        else
            pdfSuffixThisFig = '';
        end

        pdfName = [pdfBaseName pdfSuffixThisFig];

        exportgraphics(fig, fullfile(pdfSaveFolder, [pdfName '.pdf']), ...
            'ContentType', 'vector', ...
            'BackgroundColor', 'white');
    end
end

%% ===================== LOCAL FUNCTIONS =====================

function ds = add_dq_magnitude_signal(ds, idName, iqName, outputName)
    if ~ismember(idName, ds.signals.Properties.VariableNames)
        error('Derived signal error: "%s" not found in dataset.', idName);
    end

    if ~ismember(iqName, ds.signals.Properties.VariableNames)
        error('Derived signal error: "%s" not found in dataset.', iqName);
    end

    Id = ds.signals.(idName);
    Iq = ds.signals.(iqName);

    ds.signals.(outputName) = sqrt(Id.^2 + Iq.^2);
end

function ds = add_rad_to_deg_signal(ds, inputName, outputName)
    if ~ismember(inputName, ds.signals.Properties.VariableNames)
        warning('Derived signal warning: "%s" not found in dataset. "%s" was not created.', ...
            inputName, outputName);
        return;
    end

    ds.signals.(outputName) = rad2deg(ds.signals.(inputName));
end

function ds = add_signal_difference(ds, signal1Name, signal2Name, outputName, wrapToPiRange, outputInDegrees)
    if nargin < 5
        wrapToPiRange = false;
    end

    if nargin < 6
        outputInDegrees = false;
    end

    if ~ismember(signal1Name, ds.signals.Properties.VariableNames)
        error('Derived signal error: "%s" not found in dataset.', signal1Name);
    end

    if ~ismember(signal2Name, ds.signals.Properties.VariableNames)
        error('Derived signal error: "%s" not found in dataset.', signal2Name);
    end

    signal1 = ds.signals.(signal1Name);
    signal2 = ds.signals.(signal2Name);

    differenceSignal = signal1 - signal2;

    if wrapToPiRange
        differenceSignal = mod(differenceSignal + pi, 2*pi) - pi;
    end

    if outputInDegrees
        differenceSignal = rad2deg(differenceSignal);
    end

    ds.signals.(outputName) = differenceSignal;
end