%% batch_csv_to_mat_with_inf_names.m
% Recursively find folders with PSCAD CSV files, rebuild one MAT per folder,
% and name signals using the matching PSCAD .inf file.
%
% Works like this:
% - each folder with CSVs is treated as one dataset
% - the matching .inf file is parsed for Desc / Group / Units
% - CSV file _01 maps to channels 1:10, _02 maps to 11:20, etc.
% - one MAT file is saved in the same folder
%
% After the first "cleanup rebuild", set overwriteExistingMAT = false again.

clear; clc;

%% ===== USER SETTINGS =====
rootFolder = 'C:\Users\Folder';
overwriteExistingMAT = true;   % true = rebuild old MATs, false = skip if MAT already exists
%% =========================

fprintf('Root folder: %s\n', rootFolder);

if ~isfolder(rootFolder)
    error('Root folder does not exist: %s', rootFolder);
end

folderList = strsplit(genpath(rootFolder), pathsep);
processedCount = 0;
skippedCount   = 0;

for i = 1:numel(folderList)
    currentFolder = folderList{i};

    if isempty(currentFolder) || ~isfolder(currentFolder)
        continue;
    end

    csvFiles = dir(fullfile(currentFolder, '*.csv'));
    if isempty(csvFiles)
        continue;
    end

    % Sort CSVs by name
    [~, idx] = sort({csvFiles.name});
    csvFiles = csvFiles(idx);

    % Find matching INF
    infFiles = dir(fullfile(currentFolder, '*.inf'));
    if isempty(infFiles)
        fprintf('\nSkipping (no INF file found): %s\n', currentFolder);
        skippedCount = skippedCount + 1;
        continue;
    end

    infFile = pickMatchingInf(csvFiles, infFiles);
    infPath = fullfile(currentFolder, infFile.name);

    % Prefer MAT name based on INF base name
    [~, testName, ~] = fileparts(infFile.name);
    matPath = fullfile(currentFolder, [testName '.mat']);

    if isfile(matPath) && ~overwriteExistingMAT
        fprintf('\nSkipping (MAT already exists): %s\n', matPath);
        skippedCount = skippedCount + 1;
        continue;
    end

    fprintf('\nProcessing folder: %s\n', currentFolder);
    fprintf('  INF: %s\n', infFile.name);

    % Parse INF channel metadata
    channelInfo = parsePscadInf(infPath);

    if isempty(channelInfo)
        warning('No channel metadata could be parsed from INF: %s', infPath);
    end

    timeVec = [];
    signalTables = {};
    mapRows = table();

    usedNames = {};

    for k = 1:numel(csvFiles)
        csvName = csvFiles(k).name;
        csvPath = fullfile(currentFolder, csvName);
        T = readtable(csvPath);

        if isempty(T) || width(T) < 2
            warning('Skipping empty/invalid CSV: %s', csvPath);
            continue;
        end

        % Determine output file number from suffix _01, _02, etc.
        outFileNum = extractOutputFileNumber(csvName, k);

        % First column is time
        thisTime = T{:,1};

        if isempty(timeVec)
            timeVec = thisTime;
        else
            if numel(thisTime) ~= numel(timeVec)
                error('Time length mismatch in %s', csvPath);
            end
        end

        % Signal columns only
        signalValues = T{:,2:end};
        nSignalsThisFile = size(signalValues, 2);

        matlabNames = cell(1, nSignalsThisFile);
        descList    = strings(nSignalsThisFile, 1);
        groupList   = strings(nSignalsThisFile, 1);
        unitsList   = strings(nSignalsThisFile, 1);
        chanNums    = zeros(nSignalsThisFile, 1);

        for j = 1:nSignalsThisFile
            % PSCAD mapping:
            % channel = (column_in_file - 1) + 10*(file_number - 1)
            % Here j = signal column index excluding time, so channel = j + 10*(file-1)
            chanNum = j + 10*(outFileNum - 1);
            chanNums(j) = chanNum;

            if ~isempty(channelInfo) && any(channelInfo.ChannelNumber == chanNum)
                row = channelInfo(channelInfo.ChannelNumber == chanNum, :);
                desc  = string(row.Desc(1));
                group = string(row.Group(1));
                units = string(row.Units(1));
            else
                desc  = "";
                group = "";
                units = "";
            end

            if strlength(strtrim(desc)) == 0
                desc = "Ch" + sprintf('%03d', chanNum);
            end

            matlabName = makeFriendlyUniqueName(desc, chanNum, usedNames);
            usedNames{end+1} = matlabName; %#ok<SAGROW>

            matlabNames{j} = matlabName;
            descList(j)  = desc;
            groupList(j) = group;
            unitsList(j) = units;
        end

        sigTable = array2table(signalValues, 'VariableNames', matlabNames);
        signalTables{end+1} = sigTable; %#ok<SAGROW>

        thisMap = table( ...
            chanNums, ...
            repmat(string(csvName), nSignalsThisFile, 1), ...
            repmat(outFileNum, nSignalsThisFile, 1), ...
            (2:(nSignalsThisFile+1))', ...
            descList, ...
            groupList, ...
            unitsList, ...
            string(matlabNames)', ...
            'VariableNames', { ...
                'ChannelNumber', ...
                'CsvFile', ...
                'OutputFileNumber', ...
                'CsvColumn', ...
                'Desc', ...
                'Group', ...
                'Units', ...
                'MatlabName' ...
            });

        mapRows = [mapRows; thisMap]; %#ok<AGROW>
    end

    if isempty(signalTables)
        fprintf('  No usable CSVs found. Skipping.\n');
        skippedCount = skippedCount + 1;
        continue;
    end

    signals = horzcat(signalTables{:});
    allData = [table(timeVec, 'VariableNames', {'Time'}), signals];

    dataset = struct();
    dataset.testName      = testName;
    dataset.sourceFolder  = currentFolder;
    dataset.infFile       = infFile.name;
    dataset.csvFiles      = {csvFiles.name};
    dataset.createdOn     = datetime('now');

    % Main user-facing outputs
    dataset.time          = timeVec;
    dataset.signals       = signals;     % signal table only
    dataset.all           = allData;     % time + signals
    dataset.signalMap     = mapRows;     % channel mapping / metadata

    % Convenience
    dataset.variableNames = signals.Properties.VariableNames;
    dataset.originalDesc  = mapRows.Desc;

    save(matPath, 'dataset', '-v7.3');
    fprintf('  Saved: %s\n', matPath);

    processedCount = processedCount + 1;
end

fprintf('\nDone.\nProcessed folders: %d\nSkipped folders: %d\n', processedCount, skippedCount);

%% ================= LOCAL FUNCTIONS =================

function infFile = pickMatchingInf(csvFiles, infFiles)
    % Try to match INF base name to the CSV base name without _01/_02 suffix.
    firstCsv = csvFiles(1).name;
    [~, csvBase, ~] = fileparts(firstCsv);
    expectedBase = regexprep(csvBase, '_\d+$', '');

    matchIdx = find(strcmpi(expectedBase + ".inf", string({infFiles.name})), 1);

    if ~isempty(matchIdx)
        infFile = infFiles(matchIdx);
    else
        infFile = infFiles(1);
    end
end

function outFileNum = extractOutputFileNumber(fileName, fallbackNum)
    [~, baseName, ~] = fileparts(fileName);
    tok = regexp(baseName, '_(\d+)$', 'tokens', 'once');

    if isempty(tok)
        outFileNum = fallbackNum;
    else
        outFileNum = str2double(tok{1});
    end
end

function channelInfo = parsePscadInf(infPath)
    fid = fopen(infPath, 'r');
    if fid == -1
        error('Could not open INF file: %s', infPath);
    end

    channelNums = [];
    descs  = {};
    groups = {};
    units  = {};

    cleanupObj = onCleanup(@() fclose(fid));

    while ~feof(fid)
        line = strtrim(fgetl(fid));
        if ~ischar(line) || isempty(line)
            continue;
        end

        % Typical PSCAD line:
        % PGB(1)  Output  Desc="Fund - mag"  Group="Main"  Max=25.0  Min=0.0  Units=""
        tok = regexp(line, 'PGB\((\d+)\)', 'tokens', 'once');
        if isempty(tok)
            continue;
        end

        chNum = str2double(tok{1});
        desc  = extractQuotedField(line, 'Desc');
        group = extractQuotedField(line, 'Group');
        unit  = extractQuotedField(line, 'Units');

        channelNums(end+1,1) = chNum; %#ok<AGROW>
        descs{end+1,1}  = desc; %#ok<AGROW>
        groups{end+1,1} = group; %#ok<AGROW>
        units{end+1,1}  = unit; %#ok<AGROW>
    end

    channelInfo = table( ...
        channelNums, ...
        string(descs), ...
        string(groups), ...
        string(units), ...
        'VariableNames', {'ChannelNumber','Desc','Group','Units'});

    if ~isempty(channelInfo)
        [~, order] = sort(channelInfo.ChannelNumber);
        channelInfo = channelInfo(order, :);
    end
end

function value = extractQuotedField(line, fieldName)
    pat = fieldName + "=""([^""]*)""";
    tok = regexp(line, pat, 'tokens', 'once');

    if isempty(tok)
        value = "";
    else
        value = string(tok{1});
    end
end

function matlabName = makeFriendlyUniqueName(desc, chanNum, usedNames)
    baseName = matlab.lang.makeValidName(char(desc), 'ReplacementStyle', 'underscore');

    if isempty(baseName)
        baseName = sprintf('Ch%03d', chanNum);
    end

    matlabName = baseName;

    if any(strcmp(matlabName, usedNames))
        matlabName = sprintf('%s_ch%03d', baseName, chanNum);
    end

    while any(strcmp(matlabName, usedNames))
        matlabName = [matlabName '_dup'];
    end
end