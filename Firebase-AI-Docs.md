Documentation:

Build multi-turn conversations (chat) using the Gemini API

Using the Gemini API, you can build freeform conversations across multiple turns. The Firebase AI Logic SDK simplifies the process by managing the state of the conversation, so unlike with generateContent() (or generateContentStream()), you don't have to store the conversation history yourself.

arrow_downward Jump to code for text-only chat arrow_downward Jump to code for iterative image editing arrow_downward Jump to code for streamed responses

Before you begin

Click your Gemini API provider to view provider-specific content and code on this page.

Gemini Developer API  Vertex AI Gemini API
If you haven't already, complete the getting started guide, which describes how to set up your Firebase project, connect your app to Firebase, add the SDK, initialize the backend service for your chosen Gemini API provider, and create a GenerativeModel instance.

All our docs assume that you're using the latest versions of the Firebase AI Logic SDKs.
For testing and iterating on your prompts, we recommend using Google AI Studio.
Check out helpful resources

Swift
Kotlin
Java
Web
Dart
Unity
Try out the quickstart app

Use the quickstart app to try out the SDK quickly and see a complete implementation of various use cases. Or use the quickstart app if you don't have your own Flutter app. To use the quickstart app, you'll need to connect it to a Firebase project.

Go to the quickstart app

Build a text-only chat experience

Before trying this sample, complete the Before you begin section of this guide to set up your project and app.
In that section, you'll also click a button for your chosen Gemini API provider so that you see provider-specific content on this page.
To build a multi-turn conversation (like chat), start off by initializing the chat by calling startChat(). Then use sendMessage() to send a new user message, which will also append the message and the response to the chat history.

There are two possible options for role associated with the content in a conversation:

user: the role which provides the prompts. This value is the default for calls to sendMessage(), and the function throws an exception if a different role is passed.
model: the role which provides the responses. This role can be used when calling startChat() with existing history.
Note: If you'd like to provide more initial context for the model to help steer its behavior based on your specific needs and use cases, consider setting system instructions.
Swift
Kotlin
Java
Web
Dart
Unity
You can call startChat() and sendMessage() to send a new user message:



import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Initialize FirebaseApp
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

// Initialize the Gemini Developer API backend service
// Create a `GenerativeModel` instance with a model that supports your use case
final model =
      FirebaseAI.googleAI().generativeModel(model: 'gemini-3-flash-preview');


// Initialize the chat with history
final chat = model.startChat(
  history: [
    Content.text('Hello, I have 2 dogs in my house.'),
    Content.model([const TextPart('Great to meet you. What would you like to know?')]),
  ],
);
// Send a message to the chat
final response = await chat.sendMessage(Content.text('How many paws are in my house?'));
print(response.text);
Learn how to choose a model appropriate for your use case and app.

Iterate and edit images using multi-turn chat

Before trying this sample, complete the Before you begin section of this guide to set up your project and app.
In that section, you'll also click a button for your chosen Gemini API provider so that you see provider-specific content on this page.
Important: Image output from Gemini is supported by gemini-2.5-flash-image, but it's not supported by the standard Flash models like gemini-2.5-flash.
Using multi-turn chat, you can iterate with a Gemini model on the images that it generates or that you supply.

Make sure to create a GenerativeModel instance, include response modalities of TEXT and IMAGE in your model configuration (or exclude TEXT if you only want image output), and call startChat() and sendMessage() to send new user messages.

Important: If you're not familiar with the chat capability of the SDKs, we recommend reviewing the text-only chat example.
Swift
Kotlin
Java
Web
Dart
Unity


import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

// Initialize the Gemini Developer API backend service
// Create a `GenerativeModel` instance with a Gemini model that supports image output
final model = FirebaseAI.googleAI().generativeModel(
  model: 'gemini-2.5-flash-image',
  // Configure the model to respond with text and images (required)
  generationConfig: GenerationConfig(responseModalities: [ResponseModalities.text, ResponseModalities.image]),
);

// Prepare an image for the model to edit
final image = await File('scones.jpg').readAsBytes();
final imagePart = InlineDataPart('image/jpeg', image);

// Provide an initial text prompt instructing the model to edit the image
final prompt = TextPart("Edit this image to make it look like a cartoon");

// Initialize the chat
final chat = model.startChat();

// To generate an initial response, send a user message with the image and text prompt
final response = await chat.sendMessage([
  Content.multi([prompt,imagePart])
]);

// Inspect the returned image
if (response.inlineDataParts.isNotEmpty) {
  final imageBytes = response.inlineDataParts[0].bytes;
  // Process the image
} else {
  // Handle the case where no images were generated
  print('Error: No images were generated.');
}

// Follow up requests do not need to specify the image again
final followUpResponse = await chat.sendMessage([
  Content.text("But make it old-school line drawing style")
]);

// Inspect the returned image
if (followUpResponse.inlineDataParts.isNotEmpty) {
  final followUpImageBytes = response.inlineDataParts[0].bytes;
  // Process the image
} else {
  // Handle the case where no images were generated
  print('Error: No images were generated.');
}
Stream the response

Before trying this sample, complete the Before you begin section of this guide to set up your project and app.
In that section, you'll also click a button for your chosen Gemini API provider so that you see provider-specific content on this page.
You can achieve faster interactions by not waiting for the entire result from the model generation, and instead use streaming to handle partial results. To stream the response, call sendMessageStream().

View example: Stream chat responses



What else can you do?

Learn how to count tokens before sending long prompts to the model.
Set up Cloud Storage for Firebase so that you can include large files in your multimodal requests and have a more managed solution for providing files in prompts. Files can include images, PDFs, video, and audio.
Start thinking about preparing for production (see the production checklist):
Set up Firebase App Check as early as possible to help protect the Gemini API from abuse by unauthorized clients.
Integrate Firebase Remote Config to update values in your app (like model name) without releasing a new app version.
Try out other capabilities

Generate text from text-only prompts.
Generate text by prompting with various file types, like images, PDFs, video, and audio.
Generate structured output (like JSON) from both text and multimodal prompts.
Generate and edit images from both text and multimodal prompts.
Use tools (like function calling and grounding with Google Search) to connect a Gemini model to other parts of your app and external systems and information.


Function calling using the Gemini API

Generative models are powerful at solving many types of problems. However, they are constrained by limitations like:

They are frozen after training, leading to stale knowledge.
They can't query or modify external data.
Function calling can help you overcome some of these limitations. Function calling is sometimes referred to as tool use because it allows a model to use external tools such as APIs and functions to generate its final response.



This guide shows you how you might implement a function call setup similar to the scenario described in the next major section of this page. At a high-level, here are the steps to set up function calling in your app:

Step 1: Write a function that can provide the model with information that it needs to generate its final response (for example, the function can call an external API).
Step 2: Create a function declaration that describes the function and its parameters.
Step 3: Provide the function declaration during model initialization so that the model knows how it can use the function, if needed.
Step 4: Set up your app so that the model can send along the required information for your app to call the function.
Step 5: Pass the function's response back to the model so that the model can generate its final response.
Jump to code implementation

Overview of a function calling example

When you send a request to the model, you can also provide the model with a set of "tools" (like functions) that it can use to generate its final response. In order to utilize these functions and call them ("function calling"), the model and your app need to pass information back-and-forth to each other, so the recommended way to use function calling is through the multi-turn chat interface.

Imagine that you have an app where a user could enter a prompt like: What was the weather in Boston on October 17, 2024?.

The Gemini models may not know this weather information; however, imagine that you know of an external weather service API that can provide it. You can use function calling to give the Gemini model a pathway to that API and its weather information.

First, you write a function fetchWeather in your app that interacts with this hypothetical external API, which has this input and output:

Parameter	Type	Required	Description
Input
location	Object	Yes	The name of the city and its state for which to get the weather.
Only cities in the USA are supported. Must always be a nested object of city and state.
date	String	Yes	Date for which to fetch the weather (must always be in YYYY-MM-DD format).
Output
temperature	Integer	Yes	Temperature (in Fahrenheit)
chancePrecipitation	String	Yes	Chance of precipitation (expressed as a percentage)
cloudConditions	String	Yes	Cloud conditions (one of clear, partlyCloudy, mostlyCloudy, cloudy)
When initializing the model, you tell the model that this fetchWeather function exists and how it can be used to process incoming requests, if needed. This is called a "function declaration". The model does not call the function directly. Instead, as the model is processing the incoming request, it decides if the fetchWeather function can help it respond to the request. If the model decides that the function can indeed be useful, the model generates structured data that will help your app call the function.

Look again at the incoming request: What was the weather in Boston on October 17, 2024?. The model would likely decide that the fetchWeather function can help it generate a response. The model would look at what input parameters are needed for fetchWeather and then generate structured input data for the function that looks roughly like this:


{
  functionName: fetchWeather,
  location: {
    city: Boston,
    state: Massachusetts  // the model can infer the state from the prompt
  },
  date: 2024-10-17
}
The model passes this structured input data to your app so that your app can call the fetchWeather function. When your app receives the weather conditions back from the API, it passes the information along to the model. This weather information allows the model to complete its final processing and generate its response to the initial request of What was the weather in Boston on October 17, 2024?

The model might provide a final natural-language response like: On October 17, 2024, in Boston, it was 38 degrees Fahrenheit with partly cloudy skies.

Diagram showing how function calling involves the model interacting with a function in your app 

You can learn more about function calling in the Gemini Developer API documentation.
Implement function calling

The following steps in this guide show you how to implement a function call setup similar to the workflow described in Overview of a function calling example (see the top section of this page).

Before you begin

Click your Gemini API provider to view provider-specific content and code on this page.

Gemini Developer API  Vertex AI Gemini API
If you haven't already, complete the getting started guide, which describes how to set up your Firebase project, connect your app to Firebase, add the SDK, initialize the backend service for your chosen Gemini API provider, and create a GenerativeModel instance.

All our docs assume that you're using the latest versions of the Firebase AI Logic SDKs.
For testing and iterating on your prompts, we recommend using Google AI Studio.
Step 1: Write the function

Imagine that you have an app where a user could enter a prompt like: What was the weather in Boston on October 17, 2024?. The Gemini models may not know this weather information; however, imagine that you know of an external weather service API that can provide it. The scenario in this guide relies on this hypothetical external API.

Write the function in your app that will interact with the hypothetical external API and provide the model with the information it needs to generate its final request. In this weather example, it will be a fetchWeather function that makes the call to this hypothetical external API.

Note: The functions you provide to the model aren't required to call an external API. They could also do things like provide formulas for calculating a value, query a database, return search results across documents, etc.
Swift
Kotlin
Java
Web
Dart
Unity

// This function calls a hypothetical external API that returns
// a collection of weather information for a given location on a given date.
// `location` is an object of the form { city: string, state: string }
Future<Map<String, Object?>> fetchWeather(
  Location location, String date
) async {

  // TODO(developer): Write a standard function that would call to an external weather API.

  // For demo purposes, this hypothetical response is hardcoded here in the expected format.
  final apiResponse = {
    'temperature': 38,
    'chancePrecipitation': '56%',
    'cloudConditions': 'partlyCloudy',
  };
  return apiResponse;
}
Step 2: Create a function declaration

Create the function declaration that you'll later provide to the model (next step of this guide).

Note: This guide's example demonstrates providing only one function declaration to the model, but you can provide up to 128 function declarations to the model for it to choose among.
In your declaration, include as much detail as possible in the descriptions for the function and its parameters.

The model uses the information in the function declaration to determine which function to select and how to provide parameter values for the actual call to the function. See Additional behaviors and options later on this page for how the model may choose among the functions, as well as how you can control that choice.

Note the following about the schema that you provide:

You must provide function declarations in a schema format that's compatible with the OpenAPI schema. Vertex AI offers limited support of the OpenAPI schema.

The following attributes are supported: type, nullable, required, format, description, properties, items, enum.
The following attributes are not supported: default, optional, maximum, oneOf.
By default, for Firebase AI Logic SDKs, all fields are considered required unless you specify them as optional in an optionalProperties array. For these optional fields, the model can populate the fields or skip them. Note that this is opposite from the default behavior of the two Gemini API providers if you use their server SDKs or their API directly.
For best practices related to the function declarations, including tips for names and descriptions, see Best practices in the Gemini Developer API documentation.

Here's how you can write a function declaration:

Swift
Kotlin
Java
Web
Dart
Unity

final fetchWeatherTool = FunctionDeclaration(
    'fetchWeather',
    'Get the weather conditions for a specific city on a specific date.',
    parameters: {
      'location': Schema.object(
        description:
          'The name of the city and its state for which to get'
          'the weather. Only cities in the USA are supported.',
        properties: {
          'city': Schema.string(
             description: 'The city of the location.'
           ),
          'state': Schema.string(
             description: 'The US state of the location.'
          ),
        },
      ),
      'date': Schema.string(
        description:
          'The date for which to get the weather. Date must be in the format: YYYY-MM-DD.'
      ),
    },
  );
Step 3: Provide the function declaration during model initialization

The maximum number of function declarations that you can provide with the request is 128. See Additional behaviors and options later on this page for how the model may choose among the functions, as well as how you can control that choice (using a toolConfig to set the function calling mode).

Swift
Kotlin
Java
Web
Dart
Unity


import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Initialize FirebaseApp
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

// Initialize the Gemini Developer API backend service
// Create a `GenerativeModel` instance with a model that supports your use case
_functionCallModel = FirebaseAI.googleAI().generativeModel(
       model: 'gemini-3-flash-preview',
       // Provide the function declaration to the model.
       tools: [
         Tool.functionDeclarations([fetchWeatherTool]),
       ],
     );

Learn how to choose a model appropriate for your use case and app.

Step 4: Call the function to invoke the external API

If the model decides that the fetchWeather function can indeed help it generate a final response, your app needs to make the actual call to that function using the structured input data provided by the model.

Since information needs to be passed back-and-forth between the model and the app, the recommended way to use function calling is through the multi-turn chat interface.

The following code snippet shows how your app is told that the model wants to use the fetchWeather function. It also shows that the model has provided the necessary input parameter values for the function call (and its underlying external API).

In this example, the incoming request contained the prompt What was the weather in Boston on October 17, 2024?. From this prompt, the model inferred the input parameters that are required by the fetchWeather function (that is, city, state, and date).

Swift
Kotlin
Java
Web
Dart
Unity

final chat = _functionCallModel.startChat();
const prompt = 'What was the weather in Boston on October 17, 2024?';

// Send the user's question (the prompt) to the model using multi-turn chat.
var response = await chat.sendMessage(Content.text(prompt));

final functionCalls = response.functionCalls.toList();
// When the model responds with one or more function calls, invoke the function(s).
if (functionCalls.isNotEmpty) {
  for (final functionCall in functionCalls) {
    if (functionCall.name == 'fetchWeather') {
      Map<String, dynamic> location =
          functionCall.args['location']! as Map<String, dynamic>;
      var date = functionCall.args['date']! as String;
      var city = location['city'] as String;
      var state = location['state'] as String;
      final functionResult =
          await fetchWeather(Location(city, state), date);
      // Send the response to the model so that it can use the result to
      // generate text for the user.
      response = await functionCallChat.sendMessage(
        Content.functionResponse(functionCall.name, functionResult),
      );
    }
  }
} else {
  throw UnimplementedError(
    'Function not declared to the model: ${functionCall.name}',
  );
}
Step 5: Provide the function's output to the model to generate the final response

After the fetchWeather function returns the weather information, your app needs to pass it back to the model.

Then, the model performs its final processing, and generates a final natural-language response like: On October 17, 2024 in Boston, it was 38 degrees Fahrenheit with partly cloudy skies.

Swift
Kotlin
Java
Web
Dart
Unity

// Send the response from the function back to the model
// so that the model can use it to generate its final response.
response = await chat
     .sendMessage(Content.functionResponse(functionCall.name, functionResult));
Additional behaviors and options

Here are some additional behaviors for function calling that you need to accommodate in your code and options that you can control.

The model may ask to call a function again or another function.

If the response from one function call is insufficient for the model to generate its final response, then the model may ask for an additional function call, or ask for a call to an entirely different function. The latter can only happen if you provide more than one function to the model in your function declaration list.

Your app needs to accommodate that the model may ask for additional function calls.

The model may ask to call multiple functions at the same time.

You can provide up to 128 functions in your function declaration list to the model. Given this, the model may decide that multiple functions are needed to help it generate its final response. And it might decide to call some of these functions at the same time – this is called parallel function calling.

Your app needs to accommodate that the model may ask for multiple functions running at the same time, and your app needs to provide all the responses from the functions back to the model.

You can control how and if the model can ask to call functions.

You can place some constraints on how and if the model should use the provided function declarations. This is called setting the function calling mode. Here are some examples:

Instead of allowing the model to choose between an immediate natural language response and a function call, you can force it to always use function calls. This is called forced function calling.
If you provide multiple function declarations, you can restrict the model to using only a subset of the functions provided.
You implement these constraints (or modes) by adding a tool configuration (toolConfig) along with the prompt and the function declarations. In the tool configuration, you can specify one of the following modes. The most useful mode is ANY.

Mode	Description
AUTO	The default model behavior. The model decides whether to use a function call or a natural language response.
ANY	The model must use function calls ("forced function calling"). To limit the model to a subset of functions, specify the allowed function names in allowedFunctionNames.
NONE	The model must not use function calls. This behavior is equivalent to a model request without any associated function declarations.


Stream the response

Before trying this sample, complete the Before you begin section of this guide to set up your project and app.
In that section, you'll also click a button for your chosen Gemini API provider so that you see provider-specific content on this page.
You can achieve faster interactions by not waiting for the entire result from the model generation, and instead use streaming to handle partial results. To stream the response, call sendMessageStream().

View example: Stream chat responses

Swift
Kotlin
Java
Web
Dart
Unity
You can call startChat() and sendMessageStream() to stream responses from the model:



import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Initialize FirebaseApp
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

// Initialize the Gemini Developer API backend service
// Create a `GenerativeModel` instance with a model that supports your use case
final model =
      FirebaseAI.googleAI().generativeModel(model: 'gemini-3-flash-preview');


// Initialize the chat with history
final chat = model.startChat(
  history: [
    Content.text('Hello, I have 2 dogs in my house.'),
    Content.model([const TextPart('Great to meet you. What would you like to know?')]),
  ],
);
// Send a message to the chat
final response = await chat.sendMessageStream(Content.text('How many paws are in my house?'));
await for (final chunk in response) {
  print(chunk.text);
}

Generate structured output (like JSON and enums) using the Gemini API
The Gemini API returns responses as unstructured text by default. However, some use cases require structured text, like JSON. For example, you might be using the response for other downstream tasks that require an established data schema.


To ensure that the model's generated output always adheres to a specific schema, you can define a response schema which works like a blueprint for model responses. You can then directly extract data from the model's output with less post-processing.

Here are some examples:

Ensure that a model's response produces valid JSON and conforms to your provided schema.
For example, the model can generate structured entries for recipes that always include the recipe name, list of ingredients, and steps. You can then more easily parse and display this information in the UI of your app.
Constrain how a model can respond during classification tasks.
For example, you can have the model annotate text with a specific set of labels (for instance, a specific set of enums like positive and negative), rather than labels that the model produces (which could have a degree of variability like good, positive, negative, or bad).
Note: Using a response schema to generate structured output is sometimes called "JSON mode" or "controlled generation".
This guide shows you how to generate JSON output by providing a responseSchema in a call to generateContent. It focuses on text-only input, but Gemini can also produce structured responses to multimodal requests that include images, videos, and audio as input.

At the bottom of this page are more examples, like how to generate enum values as output.

Before you begin

Click your Gemini API provider to view provider-specific content and code on this page.

Gemini Developer API  Vertex AI Gemini API
If you haven't already, complete the getting started guide, which describes how to set up your Firebase project, connect your app to Firebase, add the SDK, initialize the backend service for your chosen Gemini API provider, and create a GenerativeModel instance.

All our docs assume that you're using the latest versions of the Firebase AI Logic SDKs.
For testing and iterating on your prompts, we recommend using Google AI Studio.
Step 1: Define a response schema

Define a response schema to specify the structure of a model's output, the field names, and the expected data type for each field.

When a model generates its response, it uses the field name and context from your prompt. To make sure that your intent is clear, we recommend using a clear structure, unambiguous field names, and even descriptions as needed.

Considerations for response schemas

Keep the following in mind when writing your response schema:

The size of the response schema counts towards the input token limit.
The response schema feature supports the following response MIME types:

application/json: output JSON as defined in the response schema (useful for structured output requirements)
text/x.enum: output an enum value as defined in the response schema (useful for classification tasks)
The response schema feature supports the following schema fields:

enum
items
maxItems
nullable
properties
required
If you use an unsupported field, the model can still handle your request, but it ignores the field. Note that the list above is a subset of the OpenAPI 3.0 schema object.
By default, for Firebase AI Logic SDKs, all fields are considered required unless you specify them as optional in an optionalProperties array. For these optional fields, the model can populate the fields or skip them. Note that this is opposite from the default behavior of the two Gemini API providers if you use their server SDKs or their API directly.
Step 2: Generate JSON output using your response schema

Before trying this sample, complete the Before you begin section of this guide to set up your project and app.
In that section, you'll also click a button for your chosen Gemini API provider so that you see provider-specific content on this page.
The following example shows how to generate structured JSON output.

When you create the GenerativeModel instance, specify the appropriate responseMimeType (in this example, application/json) as well as the responseSchema that you want the model to use.

Swift
Kotlin
Java
Web
Dart
Unity


import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Provide a JSON schema object using a standard format.
// Later, pass this schema object into `responseSchema` in the generation config.
final jsonSchema = Schema.object(
        properties: {
          'characters': Schema.array(
            items: Schema.object(
              properties: {
                'name': Schema.string(),
                'age': Schema.integer(),
                'species': Schema.string(),
                'accessory':
                    Schema.enumString(enumValues: ['hat', 'belt', 'shoes']),
              },
            ),
          ),
        },
        optionalProperties: ['accessory'],
      );


// Initialize FirebaseApp
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

// Initialize the Gemini Developer API backend service
// Create a `GenerativeModel` instance with a model that supports your use case
final model =
      FirebaseAI.googleAI().generativeModel(
        model: 'gemini-3-flash-preview',
        // In the generation config, set the `responseMimeType` to `application/json`
        // and pass the JSON schema object into `responseSchema`.
        generationConfig: GenerationConfig(
            responseMimeType: 'application/json', responseSchema: jsonSchema));

final prompt = "For use in a children's card game, generate 10 animal-based characters.";
final response = await model.generateContent([Content.text(prompt)]);
print(response.text);

Learn how to choose a model appropriate for your use case and app.

Additional examples

Here are some additional examples of how you can use and generate structured output.
Generate enum values as output

Before trying this sample, complete the Before you begin section of this guide to set up your project and app.
In that section, you'll also click a button for your chosen Gemini API provider so that you see provider-specific content on this page.
The following example shows how to use a response schema for a classification task. The model is asked to identify the genre of a movie based on its description. The output is one plain-text enum value that the model selects from a list of values that are defined in the provided response schema.

To perform this structured classification task, you need to specify during model initialization the appropriate responseMimeType (in this example, text/x.enum) as well as the responseSchema that you want the model to use.

Swift
Kotlin
Java
Web
Dart
Unity


import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Provide an enum schema object using a standard format.
// Later, pass this schema object into `responseSchema` in the generation config.
final enumSchema = Schema.enumString(enumValues: ['drama', 'comedy', 'documentary']);

// Initialize FirebaseApp
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

// Initialize the Gemini Developer API backend service
// Create a `GenerativeModel` instance with a model that supports your use case
final model =
      FirebaseAI.googleAI().generativeModel(
        model: 'gemini-3-flash-preview',
        // In the generation config, set the `responseMimeType` to `text/x.enum`
        // and pass the enum schema object into `responseSchema`.
        generationConfig: GenerationConfig(
            responseMimeType: 'text/x.enum', responseSchema: enumSchema));

final prompt = """
      The film aims to educate and inform viewers about real-life subjects, events, or people.
      It offers a factual record of a particular topic by combining interviews, historical footage, 
      and narration. The primary purpose of a film is to present information and provide insights
      into various aspects of reality.
      """;
final response = await model.generateContent([Content.text(prompt)]);
print(response.text);


Grounding with Google Search

Grounding with Google Search connects a Gemini model to real-time, publicly-available web content. This allows the model to provide more accurate, up-to-date answers and cite verifiable sources beyond its knowledge cutoff.

Grounding with Google Search has the following benefits:

Increase factual accuracy: Reduce model hallucinations by basing responses on real-world information.
Access real-time information: Answer questions about recent events and topics.
Provide sources: Build user trust or allow users to browse relevant sites by showing the sources for the model's claims.
Complete more complex tasks: Retrieve artifacts and relevant images, videos, or other media to assist in reasoning tasks.
Improve region or language-specific responses: Find region-specific information, or assist in translating content accurately.
Note for web publishers: Grounding with Google Search does not use web pages for grounding that have disallowed Google-Extended. Web publishers can manage inclusion in Google-Extended with a robots.txt file.
Supported models

gemini-3.1-pro-preview
gemini-3-flash-preview
gemini-3.1-flash-lite
gemini-3-pro-image-preview (aka "Nano Banana Pro")
gemini-3.1-flash-image-preview (aka "Nano Banana 2")
gemini-2.5-pro
gemini-2.5-flash
gemini-3-flash-preview
Supported languages

See supported languages for Gemini models.

Ground the model with Google Search

Click your Gemini API provider to view provider-specific content and code on this page.

Gemini Developer API  Vertex AI Gemini API
Important: If a response contains "Google Search suggestions" (the searchEntryPoint field within the groundingMetadata object), then that response is a "grounded result" so you're required to comply with the "Grounding with Google Search" usage requirements, which includes how you display the result. Learn how to use and display a grounded result later on this page.
When you create the GenerativeModel instance, provide GoogleSearch as a tool that the model can use to generate its response.

Swift
Kotlin
Java
Web
Dart
Unity


import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'firebase_options.dart';

// Initialize FirebaseApp
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

// Initialize the Gemini Developer API backend service
// Create a `GenerativeModel` instance with a model that supports your use case
final model = FirebaseAI.googleAI().generativeModel(
  model: 'GEMINI_MODEL_NAME',
  // Provide Google Search as a tool that the model can use to generate its response
  tools: [
    Tool.googleSearch(),
  ],
);

final response = await model.generateContent([Content.text("Who won the euro 2024?")]);
print(response.text);

// Make sure to comply with the "Grounding with Google Search" usage requirements,
// which includes how you use and display the grounded result

Learn how to choose a model appropriate for your use case and app.

For ideal results, use a temperature of 1.0 (which is the default for all 2.5 models). Learn how to set temperature in the model's configuration.

How Grounding with Google Search works

When you use the GoogleSearch tool, the model handles the entire workflow of searching, processing, and citing information automatically.

Here's the workflow of the model:

Receive prompt: Your app sends a prompt to the Gemini model with the GoogleSearch tool enabled.
Analyze prompt: The model analyzes the prompt and determines if Google Search can improve its response.
Send queries to Google Search: If needed, the model automatically generates one or multiple search queries and executes them.
Process the Search results: The model processes the Google Search results and formulates a response to the original prompt.
Return a "grounded result": The model returns a final, user-friendly response that is grounded in the Google Search results. This response includes the model's text answer and groundingMetadata with the search queries, web results, and sources.
Note that providing Google Search as a tool to the model doesn't require the model to always use the Google Search tool to generate its response. In these cases, the response won't contain a groundingMetadata object and thus it's not a "grounded result".

Diagram showing how Grounding with Google Search involves the model interacting with Google Search

Understand the grounded result

If the model grounds its response in Google Search results, then the response includes a groundingMetadata object that contains structured data that's essential for verifying claims and building a rich source experience in your application.

Important: If a response contains "Google Search suggestions" (the searchEntryPoint field within the groundingMetadata object), then that response is a "grounded result" so you're required to comply with the "Grounding with Google Search" usage requirements, which includes how you display the result. Learn how to use and display a grounded result later on this page.
The groundingMetadata object in a "grounded result" contains the following information:

webSearchQueries: An array of the search queries sent to Google Search. This information is useful for debugging and understanding the model's reasoning process.
searchEntryPoint: Contains the HTML and CSS to render the required "Google Search suggestions". You're required to comply with the "Grounding with Google Search" usage requirements for your chosen API provider: Gemini Developer API or Vertex AI Gemini API (see Service Terms section within the Service Specific Terms). Learn how to use and display a grounded result later on this page.
groundingChunks: An array of objects containing the web sources (uri and title).
groundingSupports: An array of chunks to connect model response text to the sources in groundingChunks. Each chunk links a text segment (defined by startIndex and endIndex) to one or more groundingChunkIndices. This field helps you build inline source links. Learn how to use and display a grounded result later on this page.
Here's an example response that includes a groundingMetadata object:


{
  "candidates": [
    {
      "content": {
        "parts": [
          {
            "text": "Spain won Euro 2024, defeating England 2-1 in the final. This victory marks Spain's record fourth European Championship title."
          }
        ],
        "role": "model"
      },
      "groundingMetadata": {
        "webSearchQueries": [
          "UEFA Euro 2024 winner",
          "who won euro 2024"
        ],
        "searchEntryPoint": {
          "renderedContent": "<!-- HTML and CSS for the search widget -->"
        },
        "groundingChunks": [
          {"web": {"uri": "https://vertexaisearch.cloud.google.com.....", "title": "aljazeera.com"}},
          {"web": {"uri": "https://vertexaisearch.cloud.google.com.....", "title": "uefa.com"}}
        ],
        "groundingSupports": [
          {
            "segment": {"startIndex": 0, "endIndex": 85, "text": "Spain won Euro 2024, defeatin..."},
            "groundingChunkIndices": [0]
          },
          {
            "segment": {"startIndex": 86, "endIndex": 210, "text": "This victory marks Spain's..."},
            "groundingChunkIndices": [0, 1]
          }
        ]
      }
    }
  ]
}
Use and display a grounded result

If the model uses the Google Search tool to generate a response, it will provide a groundingMetadata object in the response.

It's required to display Google Search suggestions and required to display sources.

Beyond complying with the requirements of using the Google Search tool, displaying this information helps you and your end users to validate responses and adds avenues for further learning.

Important: This section describes basic guidance and a general pattern for how to use and display a grounded result. Make sure that you review and comply with the usage and display requirements for your chosen Gemini API provider: Gemini Developer API or Vertex AI Gemini API (see Service Terms section within the Service Specific Terms).
(Required) Display Google Search suggestions

If a response contains "Google Search suggestions", then you're required to comply with the "Grounding with Google Search" usage requirements, which includes how you display Google Search suggestions.

The groundingMetadata object contains "Google Search suggestions", specifically the searchEntryPoint field, which has a renderedContent field that provides compliant HTML and CSS styling, which you need to implement to display Search suggestions in your app.

Review the detailed information about the display and behavior requirements for Google Search suggestions in the Google Cloud documentation. Note that even though this detailed guidance is in the Vertex AI Gemini API documentation, the guidance is applicable to the Gemini Developer API provider, as well.

See example code samples later in this section.

Note: The HTML and CSS provided in the response automatically adapts to the device settings, displaying in either light or dark mode based on the preference indicated by @media(prefers-color-scheme).
(Required) Display sources

The groundingMetadata object contains structured source data, specifically the groundingSupports and groundingChunks fields. Use this information to link the model's statements directly to their sources within your UI (inline and in aggregate).

See example code samples later in this section.

Example code samples

These code samples provide generalized patterns for using and displaying the grounded result. However, it's your responsibility to make sure that your specific implementation aligns with the compliance requirements.

Swift
Kotlin
Java
Web
Dart
Unity

// ...

// Get the model's response
final text = response.text;

// Get the grounding metadata
final groundingMetadata = response.candidates.first.groundingMetadata;

// REQUIRED - display Google Search suggestions
// (renderedContent contains HTML and CSS for the search widget)
final renderedContent = groundingMetadata?.searchEntryPoint?.renderedContent;
if (renderedContent != null) {
    // TODO(developer): Display Google Search suggestions using a WebView
}

// REQUIRED - display sources
final groundingChunks = groundingMetadata?.groundingChunks;
if (groundingChunks != null) {
  for (var chunk in groundingChunks) {
    final title = chunk.web?.title;  // for example, "uefa.com"
    final uri = chunk.web?.uri;  // for example, "https://vertexaisearch.cloud.google.com..."
    // TODO(developer): show sources in the UI
  }
}

Grounding with Google Maps
Grounding with Google Maps connects a Gemini model to geospatial data from Google Maps so that you can build location-aware functionality into your apps.

Grounding with Google Maps has the following benefits:

Increase factual accuracy: Reduce model hallucinations by basing responses on Google's database of over 250 million real-world places and businesses.
Access real-time information: Answer questions using live data, such as current business hours and the real-time status of EV charging stations.
Provide visual context: Build user trust by integrating interactive map widgets, photos, and Street View directly alongside the model's location-based claims.
Note: The Firebase AI Logic SDKs do not yet support Routing, Search Along Route, or Place Answer Sources (like for getting reviews).
Supported models

gemini-3.1-pro-preview
gemini-3-flash-preview
gemini-3.1-flash-lite
gemini-2.5-pro
gemini-2.5-flash
gemini-3-flash-preview
Supported languages

See supported languages for Gemini models.

Ground the model with Google Maps

Click your Gemini API provider to view provider-specific content and code on this page.

Gemini Developer API  Vertex AI Gemini API
Important: If a response contains a groundingMetadata object, then that response is a Google Maps Grounded Result so you're required to comply with the Grounding with Google Maps usage requirements, which includes how you display the result. Learn how to meet service usage requirements later on this page.
When you create the GenerativeModel instance, provide GoogleMaps as a tool that the model can use to generate its response.

Swift
Kotlin
Java
Web
Dart
Unity


import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'firebase_options.dart';

// Initialize FirebaseApp.
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

// (Optional) Define a ToolConfig to configure the Grounding with Google Maps tool.
// You can optionally provide a location's coordinates and/or a language code
// for more relevant and personalized Google Maps results.
final toolConfig = ToolConfig(
  retrievalConfig: RetrievalConfig(
    // Example: Coordinates for New York City
    latLng: LatLng(latitude: 40.712728, longitude: -74.006015),
    // Example: Language code for English (US)
    languageCode: 'en',
  ),
);

// Initialize the Gemini Developer API backend service
// Create a `GenerativeModel` instance with a model that supports your use case.
final model = FirebaseAI.googleAI().generativeModel(
  model: 'GEMINI_MODEL_NAME',
  // Provide Google Maps as a tool that the model can use to generate its response.
  tools: [
    Tool.googleMaps(),
  ],
  // Add the configuration for the Grounding with Google Maps tool
  // (if this optional config was defined above).
  toolConfig: toolConfig,
);

final response = await model.generateContent([Content.text("restaurants near me?")]);
print(response.text);

// Make sure to comply with the "Grounding with Google Maps" usage requirements,
// which includes how you meet service usage requirements

Learn how to choose a model appropriate for your use case and app.

For ideal results, use a temperature of 1.0 (which is the default for all Gemini 2.5 and later models). Learn how to set temperature in the model's configuration.

Best practices and tips to improve results

This section describes some general best practices for using Grounding with Google Maps, as well as how to take advantage of place properties to improve results.

General best practices

Only provide the tool when needed: To optimize performance and cost, provide the model with access to the Grounding with Google Maps tool only when the use case has a clear geographical context.
Provide user location: For the most relevant and personalized responses (and when the user's location is known), include the user's location (using latitude and longitude via latLng) in the Grounding with Google Maps tool configuration.
Inform end users: Clearly inform your end users that Google Maps data is being used to answer their queries. Providing end users with the sources from Google Maps is a service usage requirement for the Grounding with Google Maps tool.
(Web SDK only) Render the Google Maps contextual widget: The contextual widget is rendered using the context token, googleMapsWidgetContextToken, which is returned in the Gemini API response and can be used to render visual content from Google Maps. For more information on the contextual widget, see Grounding with Google Maps widget in the Google Maps documentation.
Use place properties in prompts

This section lists place properties that are used to describe locations and used by Grounding with Google Maps to generate responses. These properties are used to determine the types of questions that Grounding with Google Maps can answer.

Sample place properties

This list provides an alphabetized sampling of properties about places that can be used by your model to generate responses.

Address
Curbside pickup
Debit card
Distance
Free parking lot
Live music
Menu for children
Opening hours
Payment options (such as cash or credit card)
Place answer
Pet friendly
Serves beer
Serves vegetarian food
Wheelchair accessible
Wifi
Place answers are a response from Grounding with Google Maps based on information derived from user reviews.

Example prompts that use place properties

The following examples use place properties in prompts about different types of places. Grounding with Google Maps uses the properties to understand your intent and then provides relevant answers based on the data associated with places in Google Maps.

Plan a family dinner: Determine if a restaurant is suitable for a family and if the restaurant offers a convenient service.

Example prompt: Is "The Italian Place" good for children, and do they offer takeout? What is their rating?
Check accessibility for a friend: Determine if the location meets specific accessibility needs.

Example prompt: I need a restaurant that has a wheelchair accessible entrance.
Find a location for a late-night snack: Find an open establishment serving a specific meal during a particular time.

Example prompt: Is "Burger Joint" open now? Do they serve dinner? What are their opening hours for Friday?
Meet a client for coffee: Assess the suitability of a cafe for a business meeting based on amenities, offerings, and payment options.

Example prompt: Does "Cafe Central" have Wifi? Do they serve coffee? What is their price level, and do they accept credit cards?
Note that information in the Google Maps Grounded Results might differ from actual conditions of the road.

How Grounding with Google Maps works

When you provide the model with the GoogleMaps tool, the model handles the entire workflow of searching, processing, and citing information automatically.

Here's the workflow of the model:

Receives prompt: Your app sends a prompt to the Gemini model with the GoogleMaps tool enabled.
Analyzes prompt: The model analyzes the prompt and determines if Google Maps can improve its response, for example, if the prompt contains geographical context (like "coffee shops near me," "museums in San Francisco").
Invokes the tool: The model, recognizing the geographical intent, invokes the Grounding with Google Maps tool.
Sends queries to Google Maps: The Grounding with Google Maps service queries Google Maps for relevant information (for example, places, reviews, photos, addresses, opening hours).

You can optionally include latitude and longitude in the tool's config (or even just in the prompt directly) for more relevant and personalized Google Maps results. The tool is a textual search tool and behaves similarly to searching on Google Maps, in that local queries ("near me") will use the coordinates, while specific or non-local queries are unlikely to be influenced by the explicit location.
Processes the Google Maps results: The model processes the Google Maps results and formulates a response to the original prompt.
Returns a Google Maps Grounded Result: The model returns a final, user-friendly response that is grounded in the Google Maps results. This response includes:

The model's text answer.
A groundingMetadata object with the Google Maps results and sources.
(Web SDK only) Optionally a googleMapsWidgetContextToken that lets you render a contextual Google Maps widget in your app for visual interaction. For more information on the contextual widget, see Grounding with Google Maps widget in the Google Maps documentation.
Note that providing Google Maps as a tool to the model does not require the model to always use the Google Maps tool to generate its response. In these cases, the response won't contain a groundingMetadata object and thus it's not a Google Maps Grounded Result.

Understand the grounded result

If the model grounds its response in Google Maps results, then the response includes a groundingMetadata object that contains structured data that's essential for verifying claims and building a rich source experience in your application.

Important: If a response contains a groundingMetadata object, then that response is a Google Maps Grounded Result so you're required to comply with the Grounding with Google Maps usage requirements, which includes how you display the result. Learn how to meet service usage requirements later on this page.
The groundingMetadata object in a Google Maps Grounded Result contains the following information:

groundingChunks: An array of objects containing the maps sources (uri, placeId, and title).
groundingSupports: An array of chunks to connect model response text to the sources in groundingChunks. Each chunk links a text segment (defined by startIndex and endIndex) to one or more groundingChunkIndices. This field helps you build inline source links. Learn how to meet service usage requirements later on this page.
(Web SDK only) googleMapsWidgetContextToken: A text token that can be used to render a contextual Places widget. This field is only returned when using the Web SDK and if you've set the enableWidget parameter to true.
Here's an example response that includes a groundingMetadata object:


{
  "candidates": [
    {
      "content": {
        "parts": [
          {
            "text": "CanteenM is an American restaurant with..."
          }
        ],
        "role": "model"
      },
      "groundingMetadata": {
        "groundingChunks": [
          {
            "maps": {
              "uri": "https://maps.google.com/?cid=13100894621228039586",
              "title": "Heaven on 7th Marketplace",
              "placeId": "places/ChIJ0-zA1vBZwokRon0fGj-6z7U"
            }
          }
        ],
        "groundingSupports": [
          {
            "segment": {
              "startIndex": 0,
              "endIndex": 79,
              "text": "CanteenM is an American restaurant with a 4.6-star rating and is open 24 hours."
            },
            "groundingChunkIndices": [0]
          }
        ],
        "googleMapsWidgetContextToken": "widgetcontent/..."
      }
    }
  ]
}
Service usage requirements

This section describes the service usage requirements for Grounding with Google Maps for your chosen Gemini API provider: Gemini Developer API or Vertex AI Gemini API (see Service Terms section within the Service Specific Terms).

Inform users of Google Maps sources

With each Google Maps Grounded Result, you'll receive sources in groundingChunks that support each response. The following metadata is also returned:

source uri
title
ID
In your app, when presenting results from Grounding with Google Maps, you must specify the associated Google Maps sources, and inform your users of the following:

The Google Maps sources must immediately follow the generated content that the sources support. This generated content is also referred to as Google Maps Grounded Result.
The Google Maps sources must be viewable within one user interaction.
Here's how to get values for displaying sources from the Google Maps Grounded Result:

Swift
Kotlin
Java
Web
Dart
Unity

// ...

// Get the model's response
final text = response.text;

// Get the grounding metadata
final groundingMetadata = response.candidates.first.groundingMetadata;

// Get sources
final groundingChunks = groundingMetadata?.groundingChunks;
if (groundingChunks != null) {
  for (var chunk in groundingChunks) {
    final title = chunk.maps?.title;  // for example, "Heaven on 7th Marketplace"
    final uri = chunk.maps?.uri;  // for example, "https://maps.google.com/?cid=13100894621228039586"
    final placeId = chunk.maps?.placeId;  // for example, "places/ChIJ0-zA1vBZwokRon0fGj-6z7U"
    // TODO(developer): show sources in the UI
  }
}
Display Google Maps sources with Google Maps links

For each source in groundingChunks, a link preview must be generated following these requirements:

Attribute each source to Google Maps following the Google Maps text attribution guidelines.
Display the source title provided in the response.
Link to the source using the uri from the response.
Prompt with response showing sources

You can collapse the view of the sources.

Prompt with response and sources collapsed

Optionally, you can enhance the link preview with additional content, such as:

A Google Maps favicon inserted before the Google Maps text attribution.
A photo from the source URL (og:image).
For more information about some of the Google Maps data providers and their license terms, see the Google Maps and Google Earth legal notices.

Google Maps text attribution guidelines

When you attribute sources to Google Maps within text, follow these guidelines:

Don't modify the text Google Maps in any way:

Don't change the capitalization of the text Google Maps.
Don't wrap the text Google Maps onto multiple lines.
Don't localize the text Google Maps into another language.
Prevent browsers from translating the text Google Maps by using the HTML attribute translate="no".
Style the text Google Maps as described in the following table:

Property	Style
Font family	Roboto. Loading the font is optional.
Fallback font family	Any sans serif body font already used in your product or "Sans-Serif" to invoke the default system font
Font style	Normal
Font weight	400
Font color	White, black (#1F1F1F), or gray (#5E5E5E). Maintain accessible (4.5:1) contrast against the background.
Font size	Minimum font size: 12sp
Maximum font size: 16sp
To learn about sp, see Font size units on the Material Design website.
Spacing	Normal
Example CSS

The following CSS renders the text Google Maps with the appropriate typographic style and color on a white or light background.


@import url('https://fonts.googleapis.com/css2?family=Roboto&display=swap');

.GMP-attribution {
  font-family: Roboto, Sans-Serif;
  font-style: normal;
  font-weight: 400;
  font-size: 1rem;
  letter-spacing: normal;
  white-space: nowrap;
  color: #5e5e5e;
}
Caching of context token and place ID

The Google Maps Grounded Result may include context token and place ID. You might cache, store, and export the following response data:

(Web SDK only) googleMapsWidgetContextToken
placeId
The restrictions against caching in the Grounding with Google Maps Terms don't apply to this data.

Prohibited activity and territories

Grounding with Google Maps has additional restrictions for certain content and activities to maintain a safe and reliable platform. In addition to the usage restrictions in the Terms for your chosen Gemini API provider: Gemini Developer API or Vertex AI Gemini API (see Service Terms section within the Service Specific Terms).

You won't use Grounding with Google Maps for high risk activities including emergency response services.
You won't distribute or market your application that offers Grounding with Google Maps in a Prohibited Territory. For more information, see Google Maps Platform Prohibited Territories. The list of Prohibited Territories may be updated from time to time.