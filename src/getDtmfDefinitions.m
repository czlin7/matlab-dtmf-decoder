function [lowFrequenciesHz, highFrequenciesHz, keypad] = ...
    getDtmfDefinitions()

    % Standardization: ITU-T Recommendation Q.23
    lowFrequenciesHz = ...
        [697, 770, 852, 941];

    highFrequenciesHz = ...
        [1209, 1336, 1477, 1633];

    keypad = [
        "1" "2" "3" "A";
        "4" "5" "6" "B";
        "7" "8" "9" "C";
        "*" "0" "#" "D"
    ];

end