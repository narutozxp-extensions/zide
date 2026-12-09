// The module 'vscode' contains the VS Code extensibility API
// Import the module and reference it with the alias vscode in your code below
import * as vscode from 'vscode';

import {
    LanguageClient,
    LanguageClientOptions,
    ServerOptions,
    TransportKind
} from 'vscode-languageclient/node';

let client: LanguageClient | undefined;

// This method is called when your extension is activated
// Your extension is activated the very first time the command is executed
export async function activate(context: vscode.ExtensionContext) {

    // Use the console to output diagnostic information (console.log) and errors (console.error)
    // This line of code will only be executed once when your extension is activated
    console.log('Congratulations, your extension "zide" is now active!');

    // The command has been defined in the package.json file
    // Now provide the implementation of the command with registerCommand
    // The commandId parameter must match the command field in package.json
    const disposable = vscode.commands.registerCommand('zide.helloWorld', () => {
        // The code you place here will be executed every time your command is executed
        // Display a message box to the user
        vscode.window.showInformationMessage('Hello World from ZIDE!');
    });

    context.subscriptions.push(disposable);

    const serverModule = '/home/data/zxp/vscode_extension/slang-server/build/clang-debug/bin/slang-server';

    const serverOptions: ServerOptions = {
        run: { command: serverModule },
        debug: { command: serverModule }
    };
    
    const clientOptions: LanguageClientOptions = {
        documentSelector: [
            { scheme: 'file', language: 'verilog' },
            { scheme: 'file', language: 'systemverilog' }
        ],
    };


    client = new LanguageClient(
        'zide',
        serverOptions,
        clientOptions
    );

    client.outputChannel.appendLine("Starting server...");

    await client.start();


    client.outputChannel.appendLine("Server started.");
}

// This method is called when your extension is deactivated
export async function deactivate() {
    await client?.dispose();
    client = undefined;
}
